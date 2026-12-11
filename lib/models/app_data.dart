/// Alles, was der Nutzer erzeugt: Lernstände, Tagesaktivität, Testergebnisse
/// und Einstellungen. Wird als ein JSON-Dokument lokal gespeichert.
library;

import '../logic/fsrs.dart';

String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

DateTime parseDayKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Lernzeit und Antworten einer Kategorie an einem Tag.
class CategoryActivity {
  const CategoryActivity({
    this.seconds = 0,
    this.answered = 0,
    this.correct = 0,
  });
  final int seconds;
  final int answered;
  final int correct;

  CategoryActivity operator +(CategoryActivity o) => CategoryActivity(
    seconds: seconds + o.seconds,
    answered: answered + o.answered,
    correct: correct + o.correct,
  );

  List<int> toJson() => [seconds, answered, correct];
  factory CategoryActivity.fromJson(List<dynamic> j) => CategoryActivity(
    seconds: j[0] as int,
    answered: j[1] as int,
    correct: j[2] as int,
  );
}

/// Aktivität eines Kalendertages, aufgeschlüsselt nach Kategorie.
class DayActivity {
  const DayActivity({this.byCategory = const {}, this.newCards = 0});

  /// Schlüssel ist `fachId/kategorieId`.
  final Map<String, CategoryActivity> byCategory;

  /// Anzahl der an diesem Tag erstmals beantworteten Fragen.
  final int newCards;

  int get seconds => byCategory.values.fold(0, (a, c) => a + c.seconds);
  int get answered => byCategory.values.fold(0, (a, c) => a + c.answered);
  int get correct => byCategory.values.fold(0, (a, c) => a + c.correct);

  DayActivity add(
    String categoryKey,
    CategoryActivity delta, {
    int newCards = 0,
  }) {
    final next = Map<String, CategoryActivity>.of(byCategory);
    next[categoryKey] = (next[categoryKey] ?? const CategoryActivity()) + delta;
    return DayActivity(byCategory: next, newCards: this.newCards + newCards);
  }

  Map<String, dynamic> toJson() => {
    'cat': {for (final e in byCategory.entries) e.key: e.value.toJson()},
    'new': newCards,
  };

  factory DayActivity.fromJson(Map<String, dynamic> j) => DayActivity(
    byCategory: {
      for (final e in (j['cat'] as Map<String, dynamic>).entries)
        e.key: CategoryActivity.fromJson(e.value as List<dynamic>),
    },
    newCards: j['new'] as int? ?? 0,
  );
}

/// Eine Antwort innerhalb einer abgegebenen Testprüfung.
class ExamAnswer {
  const ExamAnswer({
    required this.questionId,
    required this.selected,
    required this.correct,
    this.text,
    this.points,
    this.maxPoints,
  });
  final String questionId;
  final List<int> selected;
  final bool correct;

  /// Offene Aufgabe: die in der App notierte Antwort.
  final String? text;

  /// Erreichte und erreichbare Punkte. Nur in der Prüfungssimulation gesetzt.
  final int? points;
  final int? maxPoints;

  Map<String, dynamic> toJson() => {
    'q': questionId,
    'sel': selected,
    'ok': correct,
    'text': ?text,
    'p': ?points,
    'max': ?maxPoints,
  };
  factory ExamAnswer.fromJson(Map<String, dynamic> j) => ExamAnswer(
    questionId: j['q'] as String,
    selected: (j['sel'] as List).cast<int>(),
    correct: j['ok'] as bool,
    text: j['text'] as String?,
    points: j['p'] as int?,
    maxPoints: j['max'] as int?,
  );
}

class ExamRecord {
  const ExamRecord({
    required this.id,
    required this.title,
    required this.finishedAt,
    required this.durationSeconds,
    required this.limitSeconds,
    required this.answers,
  });

  final String id;
  final String title;
  final DateTime finishedAt;
  final int durationSeconds;
  final int limitSeconds;
  final List<ExamAnswer> answers;

  int get total => answers.length;
  int get correctCount => answers.where((a) => a.correct).length;

  /// Ob nach Punkten gewertet wird (Prüfungssimulation) statt nach der Zahl
  /// der richtigen Antworten.
  bool get scored => answers.any((a) => a.maxPoints != null);
  int get points => answers.fold(0, (sum, a) => sum + (a.points ?? 0));
  int get maxPoints => answers.fold(0, (sum, a) => sum + (a.maxPoints ?? 0));

  int get percent {
    if (scored) return maxPoints == 0 ? 0 : (points * 100 / maxPoints).round();
    return total == 0 ? 0 : (correctCount * 100 / total).round();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'at': finishedAt.millisecondsSinceEpoch,
    'dur': durationSeconds,
    'limit': limitSeconds,
    'answers': [for (final a in answers) a.toJson()],
  };

  factory ExamRecord.fromJson(Map<String, dynamic> j) => ExamRecord(
    id: j['id'] as String,
    title: j['title'] as String,
    finishedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
    durationSeconds: j['dur'] as int,
    limitSeconds: j['limit'] as int,
    answers: [
      for (final a in (j['answers'] as List).cast<Map<String, dynamic>>())
        ExamAnswer.fromJson(a),
    ],
  );
}

enum AppThemeMode { system, light, dark }

/// Sprache der Oberfläche. [system] folgt der Sprache des Geräts.
enum AppLanguage { system, de, en }

class Settings {
  const Settings({
    this.examDate,
    this.reminderEnabled = false,
    this.reminderHour = 18,
    this.reminderMinute = 0,
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.system,
    this.newPerDay = 10,
    this.soundEnabled = true,
    this.onboarded = true,
  });

  final DateTime? examDate;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final AppThemeMode themeMode;
  final AppLanguage language;

  /// Höchstzahl neuer Fragen pro Tag im Modus „Heute fällig“.
  final int newPerDay;

  /// Ob die Töne der Oberfläche abgespielt werden.
  final bool soundEnabled;

  /// Ob die Ersteinrichtung schon durchlaufen wurde. Nur beim allerersten
  /// Start ohne gespeicherte Daten ist das `false`.
  final bool onboarded;

  Settings copyWith({
    DateTime? Function()? examDate,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    AppThemeMode? themeMode,
    AppLanguage? language,
    int? newPerDay,
    bool? soundEnabled,
    bool? onboarded,
  }) => Settings(
    examDate: examDate != null ? examDate() : this.examDate,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
    newPerDay: newPerDay ?? this.newPerDay,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    onboarded: onboarded ?? this.onboarded,
  );

  Map<String, dynamic> toJson() => {
    'exam': examDate?.millisecondsSinceEpoch,
    'rem': reminderEnabled,
    'remH': reminderHour,
    'remM': reminderMinute,
    'theme': themeMode.name,
    'lang': language.name,
    'newPerDay': newPerDay,
    'sound': soundEnabled,
    'onboarded': onboarded,
  };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
    examDate: j['exam'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(j['exam'] as int),
    reminderEnabled: j['rem'] as bool? ?? false,
    reminderHour: j['remH'] as int? ?? 18,
    reminderMinute: j['remM'] as int? ?? 0,
    themeMode: AppThemeMode.values.firstWhere(
      (m) => m.name == j['theme'],
      orElse: () => AppThemeMode.system,
    ),
    language: AppLanguage.values.firstWhere(
      (l) => l.name == j['lang'],
      orElse: () => AppLanguage.system,
    ),
    newPerDay: j['newPerDay'] as int? ?? 10,
    soundEnabled: j['sound'] as bool? ?? true,
    onboarded: j['onboarded'] as bool? ?? true,
  );
}

class AppData {
  const AppData({
    this.cards = const {},
    this.days = const {},
    this.exams = const [],
    this.settings = const Settings(),
    this.mistakes = const {},
    this.bookmarks = const {},
    this.notes = const {},
  });

  /// Merkliste: IDs der Fragen mit Lesezeichen.
  final Set<String> bookmarks;

  /// Eigene Notizen je Fragen-ID.
  final Map<String, String> notes;

  /// Fehlerliste: Fragen-ID und wie oft die Frage noch richtig beantwortet
  /// werden muss, bis sie die Liste verlässt.
  final Map<String, int> mistakes;

  /// Lernstand je Fragen-ID. Fehlt eine Frage, ist sie neu.
  final Map<String, CardState> cards;

  /// Aktivität je Tag, Schlüssel im Format JJJJ-MM-TT.
  final Map<String, DayActivity> days;
  final List<ExamRecord> exams;
  final Settings settings;

  AppData copyWith({
    Map<String, CardState>? cards,
    Map<String, DayActivity>? days,
    List<ExamRecord>? exams,
    Settings? settings,
    Map<String, int>? mistakes,
    Set<String>? bookmarks,
    Map<String, String>? notes,
  }) => AppData(
    mistakes: mistakes ?? this.mistakes,
    bookmarks: bookmarks ?? this.bookmarks,
    notes: notes ?? this.notes,
    cards: cards ?? this.cards,
    days: days ?? this.days,
    exams: exams ?? this.exams,
    settings: settings ?? this.settings,
  );

  Map<String, dynamic> toJson() => {
    'version': 1,
    'cards': {for (final e in cards.entries) e.key: e.value.toJson()},
    'days': {for (final e in days.entries) e.key: e.value.toJson()},
    'exams': [for (final e in exams) e.toJson()],
    'settings': settings.toJson(),
    'mistakes': mistakes,
    'bookmarks': bookmarks.toList(),
    'notes': notes,
  };

  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
    bookmarks: (j['bookmarks'] as List? ?? const []).cast<String>().toSet(),
    notes: {
      for (final e in (j['notes'] as Map<String, dynamic>? ?? {}).entries)
        e.key: e.value as String,
    },
    mistakes: {
      for (final e in (j['mistakes'] as Map<String, dynamic>? ?? {}).entries)
        e.key: e.value as int,
    },
    cards: {
      for (final e in (j['cards'] as Map<String, dynamic>? ?? {}).entries)
        e.key: CardState.fromJson(e.value as Map<String, dynamic>),
    },
    days: {
      for (final e in (j['days'] as Map<String, dynamic>? ?? {}).entries)
        e.key: DayActivity.fromJson(e.value as Map<String, dynamic>),
    },
    exams: [
      for (final e in (j['exams'] as List? ?? []).cast<Map<String, dynamic>>())
        ExamRecord.fromJson(e),
    ],
    settings: j['settings'] == null
        ? const Settings()
        : Settings.fromJson(j['settings'] as Map<String, dynamic>),
  );
}
