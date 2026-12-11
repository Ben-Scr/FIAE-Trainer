/// Auswertungen: Streak, Fortschritt, Lernzeit und Notenschlüssel.
library;

import 'dart:math' as math;

import '../l10n/app_localizations.dart';
import '../models/app_data.dart';
import '../models/content.dart';
import 'fsrs.dart';

/// Ab so vielen beantworteten Fragen zählt ein Tag für die Streak.
const int streakGoalAnswers = 10;

/// Ob die Aktivität eines Tages für die Streak reicht.
bool dayGoalReached(DayActivity? day) =>
    (day?.answered ?? 0) >= streakGoalAnswers;

/// Pro Frage zählen höchstens so viele Sekunden als Lernzeit. Verhindert,
/// dass eine offen liegen gelassene App Lernzeit sammelt.
const int maxSecondsPerQuestion = 60;

/// Offene Aufgaben brauchen länger, für sie gilt diese Obergrenze.
const int maxSecondsPerOpenTask = 300;

int maxSecondsFor(Question question) =>
    question.isOpen ? maxSecondsPerOpenTask : maxSecondsPerQuestion;

/// Ab dieser Stabilität (in Tagen) gilt eine Frage als sicher.
const double secureStabilityDays = 21;

bool _dayCounts(Map<String, DayActivity> days, DateTime day) =>
    dayGoalReached(days[dayKey(day)]);

/// Aktuelle Streak. Ist das heutige Ziel noch offen, zählt die Serie bis
/// gestern weiter, sie reißt erst, wenn ein ganzer Tag verpasst wurde.
int currentStreak(Map<String, DayActivity> days, DateTime now) {
  var day = DateTime(now.year, now.month, now.day);
  if (!_dayCounts(days, day)) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var streak = 0;
  while (_dayCounts(days, day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

int longestStreak(Map<String, DayActivity> days) {
  final reached = [
    for (final e in days.entries)
      if (dayGoalReached(e.value)) parseDayKey(e.key),
  ]..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final day in reached) {
    run = previous != null && daysBetween(previous, day) == 1 ? run + 1 : 1;
    if (run > best) best = run;
    previous = day;
  }
  return best;
}

/// Ab diesen Streak-Längen brennt die Flamme eine Stufe stärker.
const List<int> streakTierStarts = [3, 7, 30, 100];

/// Stufe der Flamme, 0 (klein) bis 4 (ab 100 Tagen). Mit jeder Stufe wird
/// die Flamme größer und leuchtet kräftiger.
int streakTier(int streak) =>
    streakTierStarts.where((start) => streak >= start).length;

String? _streakMilestone(int streak, AppLocalizations l10n) => switch (streak) {
  3 => l10n.streakMilestone3,
  7 => l10n.streakMilestone7,
  14 => l10n.streakMilestone14,
  30 => l10n.streakMilestone30,
  50 || 100 || 200 => l10n.streakMilestoneDays(n: streak),
  365 => l10n.streakMilestone365,
  _ => null,
};

/// Besonderer Anlass am heutigen Tag: ein Meilenstein oder der Tag, an dem
/// die laufende Serie den bisherigen Rekord übertrifft. Sonst null, auch
/// solange das heutige Ziel noch offen ist.
String? streakHighlight(
  Map<String, DayActivity> days,
  DateTime now,
  AppLocalizations l10n,
) {
  final today = DateTime(now.year, now.month, now.day);
  if (!_dayCounts(days, today)) return null;
  final streak = currentStreak(days, now);
  final milestone = _streakMilestone(streak, l10n);
  if (milestone != null) return milestone;

  // Rekord vor der laufenden Serie. Gemeldet wird nur der eine Tag, an dem
  // er fällt, nicht jeder weitere Tag danach.
  final start = DateTime(today.year, today.month, today.day - streak + 1);
  final before = longestStreak({
    for (final e in days.entries)
      if (parseDayKey(e.key).isBefore(start)) e.key: e.value,
  });
  return before > 0 && streak == before + 1 ? l10n.streakRecord : null;
}

enum Mastery { fresh, learning, secure }

Mastery masteryOf(CardState? card) {
  if (card == null) return Mastery.fresh;
  return card.stability >= secureStabilityDays
      ? Mastery.secure
      : Mastery.learning;
}

/// Lernstand einer Menge von Fragen.
class Progress {
  const Progress({
    required this.fresh,
    required this.learning,
    required this.secure,
  });

  factory Progress.of(
    Iterable<Question> questions,
    Map<String, CardState> cards,
  ) {
    var fresh = 0, learning = 0, secure = 0;
    for (final q in questions) {
      switch (masteryOf(cards[q.id])) {
        case Mastery.fresh:
          fresh++;
        case Mastery.learning:
          learning++;
        case Mastery.secure:
          secure++;
      }
    }
    return Progress(fresh: fresh, learning: learning, secure: secure);
  }

  final int fresh;
  final int learning;
  final int secure;

  int get total => fresh + learning + secure;
  double get learningShare => total == 0 ? 0 : learning / total;
  double get secureShare => total == 0 ? 0 : secure / total;

  /// Fortschritt von 0 bis 1: sichere Fragen zählen voll, Fragen in Arbeit halb.
  double get value => total == 0 ? 0 : (secure + learning * 0.5) / total;
  int get percent => (value * 100).round();
}

/// Gesamtfortschritt über alle Fächer, gewichtet nach Prüfungsanteil.
double weightedProgress(Content content, Map<String, CardState> cards) {
  var sum = 0.0;
  var weights = 0;
  for (final s in content.subjects) {
    sum += Progress.of(s.questions, cards).value * s.weight;
    weights += s.weight;
  }
  return weights == 0 ? 0 : sum / weights;
}

/// Die Prognose fragt, was in so vielen Tagen noch gewusst wird. Das dämpft
/// den Effekt gerade erst gesehener Fragen, die sonst als sicher gälten.
const int readinessHorizonDays = 7;

/// Ab so vielen gelernten Fragen wird eine Prognose genannt.
const int readinessMinSeen = 10;

/// Geschätzte Wahrscheinlichkeit, eine gelernte Frage in der Prüfung zu
/// wissen.
double expectedRecall(CardState card, DateTime now) => Fsrs.retrievabilityFor(
  card.stability,
  math.max(daysBetween(card.lastReview, now), readinessHorizonDays),
);

/// Prüfungsreife: welcher Anteil einer Prüfung voraussichtlich gelöst würde.
/// Noch nicht gelernte Fragen zählen als nicht gewusst, die Schätzung ist
/// also vorsichtig.
class Readiness {
  const Readiness({
    required this.value,
    required this.coverage,
    required this.seen,
  });

  factory Readiness.of(
    Iterable<Question> questions,
    Map<String, CardState> cards,
    DateTime now,
  ) {
    var total = 0, seen = 0;
    var known = 0.0;
    for (final q in questions) {
      total++;
      final card = cards[q.id];
      if (card == null) continue;
      seen++;
      known += expectedRecall(card, now);
    }
    return Readiness(
      value: total == 0 ? 0 : known / total,
      coverage: total == 0 ? 0 : seen / total,
      seen: seen,
    );
  }

  /// Über alle Fächer, gewichtet nach ihrem Anteil an der Abschlussnote.
  factory Readiness.overall(
    Content content,
    Map<String, CardState> cards,
    DateTime now,
  ) {
    var value = 0.0, coverage = 0.0;
    var weights = 0, seen = 0;
    for (final s in content.subjects) {
      final r = Readiness.of(s.questions, cards, now);
      value += r.value * s.weight;
      coverage += r.coverage * s.weight;
      weights += s.weight;
      seen += r.seen;
    }
    return Readiness(
      value: weights == 0 ? 0 : value / weights,
      coverage: weights == 0 ? 0 : coverage / weights,
      seen: seen,
    );
  }

  /// Erwarteter Anteil der Punkte, 0 bis 1.
  final double value;

  /// Anteil der Fragen, die schon mindestens einmal beantwortet wurden.
  final double coverage;
  final int seen;

  /// Ob genug gelernt wurde, um eine Zahl zu nennen.
  bool get hasData => seen >= readinessMinSeen;
  int get percent => (value * 100).round();
  int get coveragePercent => (coverage * 100).round();

  /// Wie gut das bisher Gelernte sitzt, 0 bis 1.
  double get retention => coverage == 0 ? 0 : value / coverage;
  int get retentionPercent => (retention * 100).round();
  Grade get grade => Grade.fromPercent(percent);
}

/// Ein begonnenes Thema mit seinem Lernstand.
class TopicReadiness {
  const TopicReadiness({
    required this.subject,
    required this.category,
    required this.topic,
    required this.readiness,
  });
  final Subject subject;
  final Category category;
  final Topic topic;
  final Readiness readiness;
}

/// Unter dieser Sicherheit gilt ein begonnenes Thema als Schwachstelle.
const double weakTopicRetention = 0.8;

/// Die begonnenen Themen, in denen das Gelernte am schlechtesten sitzt.
/// Themen, die noch gar nicht angefangen wurden, zählen nicht dazu.
List<TopicReadiness> weakestTopics(
  Content content,
  Map<String, CardState> cards,
  DateTime now, {
  String? subjectId,
  int count = 3,
}) {
  final weak = <TopicReadiness>[];
  for (final subject in content.subjects) {
    if (subjectId != null && subject.id != subjectId) continue;
    for (final category in subject.categories) {
      for (final topic in category.topics) {
        final r = Readiness.of(topic.questions, cards, now);
        if (r.seen < 2 || r.retention >= weakTopicRetention) continue;
        weak.add(
          TopicReadiness(
            subject: subject,
            category: category,
            topic: topic,
            readiness: r,
          ),
        );
      }
    }
  }
  weak.sort((a, b) => a.readiness.retention.compareTo(b.readiness.retention));
  return weak.take(count).toList();
}

/// Summe der Aktivität je Kategorie über alle Tage.
Map<String, CategoryActivity> totalsByCategory(Map<String, DayActivity> days) {
  final totals = <String, CategoryActivity>{};
  for (final day in days.values) {
    for (final e in day.byCategory.entries) {
      totals[e.key] = (totals[e.key] ?? const CategoryActivity()) + e.value;
    }
  }
  return totals;
}

CategoryActivity totalActivity(Map<String, DayActivity> days) =>
    totalsByCategory(days).values
        .fold(const CategoryActivity(), (a, b) => a + b);

/// Notenschlüssel der IHK für Abschlussprüfungen.
class Grade {
  const Grade(this.value);
  final int value;

  String label(AppLocalizations l10n) => switch (value) {
    1 => l10n.gradeVeryGood,
    2 => l10n.gradeGood,
    3 => l10n.gradeSatisfactory,
    4 => l10n.gradeSufficient,
    5 => l10n.gradePoor,
    _ => l10n.gradeInsufficient,
  };

  bool get passed => value <= 4;

  factory Grade.fromPercent(int percent) {
    if (percent >= 92) return const Grade(1);
    if (percent >= 81) return const Grade(2);
    if (percent >= 67) return const Grade(3);
    if (percent >= 50) return const Grade(4);
    if (percent >= 30) return const Grade(5);
    return const Grade(6);
  }
}

String formatDuration(int seconds) {
  if (seconds < 60) return '$seconds s';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}

String formatClock(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}
