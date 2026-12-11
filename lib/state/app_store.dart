import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/storage.dart';
import '../l10n/l10n.dart';
import '../logic/fsrs.dart';
import '../logic/session.dart';
import '../logic/stats.dart';
import '../models/app_data.dart';
import '../models/content.dart';
import '../services/home_widget_service.dart';
import '../services/reminder_service.dart';
import '../services/sound_service.dart';

/// Wird beim Start in main() mit den geladenen Werten überschrieben.
final contentProvider = Provider<Content>((_) => throw UnimplementedError());
final storageProvider = Provider<Storage>((_) => throw UnimplementedError());
final initialDataProvider = Provider<AppData>((_) => const AppData());
final reminderServiceProvider = Provider<ReminderService>(
  (_) => NoopReminderService(),
);

final homeWidgetServiceProvider = Provider<HomeWidgetService>(
  (_) => NoopHomeWidgetService(),
);

final soundServiceProvider = Provider<SoundService>((_) => NoopSoundService());

/// Uhr der App. In Tests austauschbar.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Übersetzt die Selbsteinschätzung einer offenen Aufgabe in eine Bewertung
/// für den Wiederholungsplan.
Rating ratingOf(SelfRating rating) => switch (rating) {
  SelfRating.none => Rating.again,
  SelfRating.partly => Rating.hard,
  SelfRating.solved => Rating.good,
  SelfRating.easy => Rating.easy,
};

final appStoreProvider = NotifierProvider<AppStore, AppData>(AppStore.new);

class AppStore extends Notifier<AppData> {
  static const _fsrs = Fsrs();

  @override
  AppData build() => ref.read(initialDataProvider);

  DateTime get _now => ref.read(clockProvider)();

  /// Spielt einen Ton der Oberfläche, sofern Töne eingeschaltet sind.
  void playSound(UiSound sound) {
    if (!state.settings.soundEnabled) return;
    ref.read(soundServiceProvider).play(sound);
  }

  void _commit(AppData next) {
    state = next;
    ref.read(storageProvider).save(next);
    syncHomeWidget();
  }

  /// Bringt das Homescreen-Widget auf den aktuellen Stand.
  Future<void> syncHomeWidget() async {
    final service = ref.read(homeWidgetServiceProvider);
    if (!service.supported) return;
    final l10n = l10nFor(state.settings.language);
    await service.update(
      buildWidgetForecast(
        content: ref.read(contentProvider),
        data: state,
        now: _now,
        l10n: l10n,
      ),
      // Ist die Vorschau abgelaufen, wurde lange nicht gelernt: Die Streak
      // ist gerissen, und wie viel fällig ist, weiß nur die App.
      WidgetDay(
        streak: 0,
        streakLabel: l10n.widgetStreakLabel(n: 0),
        dueLabel: l10n.widgetOpenApp,
        goalReached: false,
      ),
    );
  }

  /// Verbucht eine Antwort aus einer Lernsitzung.
  ///
  /// [rating] ist `null`, wenn die Frage in derselben Sitzung wiederholt wird.
  /// Dann zählen Lernzeit und Trefferquote, der Wiederholungsplan bleibt aber
  /// unverändert, weil nur die erste Antwort etwas über das Gedächtnis aussagt.
  void recordAnswer(
    Question question, {
    required bool correct,
    required int seconds,
    Rating? rating,
  }) {
    final now = _now;
    final wasGoalReached = _goalReached(state, now);
    final previous = state.cards[question.id];

    var cards = state.cards;
    if (rating != null) {
      cards = {
        ...cards,
        question.id: _fsrs.review(
          previous,
          rating,
          now,
          examDate: state.settings.examDate,
        ),
      };
    }

    final next = state.copyWith(
      cards: cards,
      mistakes: trackMistake(state.mistakes, question.id, correct: correct),
      days: _addActivity(
        state.days,
        now,
        question.categoryKey,
        CategoryActivity(
          seconds: seconds,
          answered: 1,
          correct: correct ? 1 : 0,
        ),
        newCards: rating != null && previous == null ? 1 : 0,
      ),
    );
    _commit(next);
    if (!wasGoalReached && _goalReached(next, now)) syncReminders();
  }

  /// Bewertet die zuletzt gegebene Antwort nachträglich neu, etwa wenn nach
  /// einer richtigen Antwort „War unsicher“ gewählt wird. [previous] ist der
  /// Lernstand vor dieser Antwort, damit sie nicht doppelt zählt.
  void rerate(Question question, CardState? previous, Rating rating) {
    _commit(
      state.copyWith(
        cards: {
          ...state.cards,
          question.id: _fsrs.review(
            previous,
            rating,
            _now,
            examDate: state.settings.examDate,
          ),
        },
      ),
    );
  }

  /// Verbucht zusätzliche Lernzeit, etwa das Lesen der Erklärung.
  void addStudyTime(Question question, int seconds) {
    if (seconds <= 0) return;
    _commit(
      state.copyWith(
        days: _addActivity(
          state.days,
          _now,
          question.categoryKey,
          CategoryActivity(seconds: seconds),
        ),
      ),
    );
  }

  /// Speichert eine abgegebene Testprüfung. Die Antworten fließen in den
  /// Wiederholungsplan ein und die Prüfungszeit zählt als Lernzeit.
  void saveExam(ExamRecord record) {
    final content = ref.read(contentProvider);
    final now = _now;
    final cards = Map<String, CardState>.of(state.cards);
    var days = state.days;
    var mistakes = state.mistakes;
    final perQuestion = record.total == 0
        ? 0
        : math.min(
            maxSecondsPerQuestion,
            record.durationSeconds ~/ record.total,
          );

    for (final answer in record.answers) {
      final question = content.question(answer.questionId);
      if (question == null) continue;
      final previous = cards[question.id];
      mistakes = trackMistake(mistakes, question.id, correct: answer.correct);
      cards[question.id] = _fsrs.review(
        previous,
        question.isOpen
            ? ratingOf(SelfRating.of(answer.selected) ?? SelfRating.none)
            : (answer.correct ? Rating.good : Rating.again),
        now,
        examDate: state.settings.examDate,
      );
      days = _addActivity(
        days,
        now,
        question.categoryKey,
        CategoryActivity(
          seconds: perQuestion,
          answered: 1,
          correct: answer.correct ? 1 : 0,
        ),
        newCards: previous == null ? 1 : 0,
      );
    }
    _commit(
      state.copyWith(
        cards: cards,
        days: days,
        mistakes: mistakes,
        exams: [record, ...state.exams],
      ),
    );
    syncReminders();
  }

  /// Löscht ein gespeichertes Prüfungsergebnis. Der Lernstand bleibt.
  void deleteExam(String id) =>
      _commit(state.copyWith(exams: [...state.exams.where((e) => e.id != id)]));

  /// Nimmt eine Frage von Hand in die Fehlerliste auf oder entfernt sie.
  void setMistake(String questionId, {required bool listed}) {
    if (state.mistakes.containsKey(questionId) == listed) return;
    final next = {...state.mistakes};
    if (listed) {
      next[questionId] = mistakeClearCount;
    } else {
      next.remove(questionId);
    }
    _commit(state.copyWith(mistakes: next));
  }

  /// Setzt oder entfernt das Lesezeichen einer Frage.
  void setBookmark(String questionId, {required bool marked}) {
    if (state.bookmarks.contains(questionId) == marked) return;
    final next = {...state.bookmarks};
    if (marked) {
      next.add(questionId);
    } else {
      next.remove(questionId);
    }
    _commit(state.copyWith(bookmarks: next));
  }

  /// Speichert die eigene Notiz zu einer Frage. Ein leerer Text löscht sie.
  void setNote(String questionId, String text) {
    final trimmed = text.trim();
    if ((state.notes[questionId] ?? '') == trimmed) return;
    final next = {...state.notes};
    if (trimmed.isEmpty) {
      next.remove(questionId);
    } else {
      next[questionId] = trimmed;
    }
    _commit(state.copyWith(notes: next));
  }

  /// Ersetzt alle Nutzerdaten, etwa beim Import einer Sicherung.
  void replaceData(AppData data) {
    _commit(data);
    syncReminders();
  }

  void updateSettings(Settings settings) {
    _commit(state.copyWith(settings: settings));
    syncReminders();
  }

  /// Löscht Lernstände, Statistik und Testergebnisse. Einstellungen bleiben,
  /// ebenso Lesezeichen und Notizen: Sie sind kein Lernstand, sondern selbst
  /// Geschriebenes.
  void resetProgress() {
    _commit(
      AppData(
        settings: state.settings,
        bookmarks: state.bookmarks,
        notes: state.notes,
      ),
    );
    syncReminders();
  }

  /// Plant die Erinnerungen passend zum aktuellen Stand neu.
  Future<void> syncReminders() async {
    final now = _now;
    final l10n = l10nFor(state.settings.language);
    await ref
        .read(reminderServiceProvider)
        .schedule(
          planReminders(
            settings: state.settings,
            goalReachedToday: _goalReached(state, now),
            streak: currentStreak(state.days, now),
            now: now,
            l10n: l10n,
          ),
          l10n,
        );
  }

  static bool _goalReached(AppData data, DateTime now) =>
      dayGoalReached(data.days[dayKey(now)]);

  static Map<String, DayActivity> _addActivity(
    Map<String, DayActivity> days,
    DateTime now,
    String categoryKey,
    CategoryActivity delta, {
    int newCards = 0,
  }) {
    final key = dayKey(now);
    return {
      ...days,
      key: (days[key] ?? const DayActivity()).add(
        categoryKey,
        delta,
        newCards: newCards,
      ),
    };
  }
}
