/// Lerninhalte: Fach → Kategorie → Thema → Frage.
/// Die Inhalte kommen aus den JSON-Dateien unter assets/questions/ und
/// werden zur Laufzeit nur gelesen.
library;

/// Arten von Fragen.
///
/// Eine Antwort ist immer eine Liste ganzer Zahlen, ihre Bedeutung hängt
/// von der Art ab:
///   single, multiple  Indizes der gewählten Antwortmöglichkeiten
///   number            ein Eintrag: die eingegebene Zahl in Tausendsteln
///   order             Indizes der Einträge in der gewählten Reihenfolge
///   match             je linkem Eintrag der Index des zugeordneten rechten,
///                     -1 für „noch nichts zugeordnet“
///   open              ein Eintrag: die Selbsteinschätzung nach dem Vergleich
///                     mit der Musterlösung, siehe [SelfRating]
enum QuestionType { single, multiple, number, order, match, open }

/// Selbsteinschätzung einer offenen Aufgabe. Der Index ist zugleich der Wert,
/// der als Antwort gespeichert wird.
enum SelfRating {
  /// Nicht gewusst.
  none,

  /// Teilweise gelöst: zählt nicht als richtig, gibt aber halbe Punkte.
  partly,

  /// Gelöst.
  solved,

  /// Gelöst, und es fiel leicht.
  easy;

  bool get passed => index >= SelfRating.solved.index;

  /// Anteil der Punkte, den diese Einschätzung einbringt.
  double get share => switch (this) {
    SelfRating.none => 0,
    SelfRating.partly => 0.5,
    SelfRating.solved || SelfRating.easy => 1,
  };

  static SelfRating? of(List<int> answer) =>
      answer.length == 1 && answer.first >= 0 && answer.first < values.length
      ? values[answer.first]
      : null;
}

/// Punkte einer geschlossenen Frage in der Prüfungssimulation.
const int closedQuestionPoints = 2;

/// Wandelt eine Eingabe wie „1.250,5“ oder „12.5“ in Tausendstel um.
/// Liefert `null`, wenn die Eingabe keine Zahl ist.
int? parseNumberInput(String input) {
  var text = input.replaceAll(RegExp(r'\s'), '');
  if (text.isEmpty) return null;
  if (text.contains(',')) {
    text = text.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^-?\d{1,3}(\.\d{3})+$').hasMatch(text)) {
    // Punkte als Tausendertrennzeichen.
    text = text.replaceAll('.', '');
  }
  final value = double.tryParse(text);
  if (value == null || !value.isFinite || value.abs() > 1e12) return null;
  return (value * 1000).round();
}

/// Schreibt Tausendstel als Zahl mit Komma, ohne überflüssige Nullen.
String formatThousandths(int thousandths) {
  final negative = thousandths < 0;
  final abs = thousandths.abs();
  final whole = abs ~/ 1000;
  var fraction = (abs % 1000).toString().padLeft(3, '0');
  fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
  return '${negative ? '-' : ''}$whole${fraction.isEmpty ? '' : ',$fraction'}';
}

/// Ordner der Bilder, auf die Fragen mit `image` verweisen.
const String questionImageDir = 'assets/images/questions/';

class Question {
  Question({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    required this.correct,
    required this.explanation,
    required this.hints,
    required this.source,
    required this.subjectId,
    required this.categoryId,
    required this.topicId,
    this.lefts = const [],
    this.solution = 0,
    this.tolerance = 0,
    this.unit,
    this.image,
    this.imageAlt,
    this.modelAnswer = '',
    this.keyPoints = const [],
    this.points = closedQuestionPoints,
  });

  final String id;
  final QuestionType type;
  final String text;

  /// Auswahlfragen: die Antwortmöglichkeiten. Reihenfolge: die Einträge in
  /// richtiger Reihenfolge. Zuordnung: die rechten Einträge, passend zu
  /// [lefts]. Zahleneingabe: leer.
  final List<String> options;

  /// Nur Auswahlfragen: Indizes der richtigen Antwortmöglichkeiten.
  final Set<int> correct;

  /// Nur Zuordnung: die linken Einträge.
  final List<String> lefts;

  /// Nur Zahleneingabe: Lösung und zulässige Abweichung in Tausendsteln.
  final int solution;
  final int tolerance;

  /// Nur Zahleneingabe: Einheit hinter dem Eingabefeld, z. B. „€“.
  final String? unit;

  /// Nur offene Aufgaben: die Musterlösung. Code steht zwischen Zeilen mit
  /// drei Backticks.
  final String modelAnswer;

  /// Nur offene Aufgaben: worauf es bei der Lösung ankommt.
  final List<String> keyPoints;

  /// Erreichbare Punkte in der Prüfungssimulation.
  final int points;

  /// Optionales Bild zur Frage, etwa ein UML- oder ER-Diagramm: Pfad einer
  /// SVG- oder PNG-Datei unter assets/images/questions/.
  final String? image;

  /// Beschreibung des Bildes für Screenreader. Pflicht, wenn [image] gesetzt
  /// ist.
  final String? imageAlt;

  /// Warum die richtige Antwort richtig ist. Pflichtfeld, außer bei offenen
  /// Aufgaben: dort ist es eine optionale Anmerkung zur Musterlösung.
  final String explanation;

  /// Optionaler Hinweis je falscher Antwortmöglichkeit (Index → Text).
  final Map<int, String> hints;

  /// Optionale Quelle, z. B. ein Paragraf.
  final String? source;

  final String subjectId;
  final String categoryId;
  final String topicId;

  /// Eindeutiger Schlüssel der Kategorie über alle Fächer hinweg.
  String get categoryKey => '$subjectId/$categoryId';

  bool get isChoice =>
      type == QuestionType.single || type == QuestionType.multiple;

  bool get isOpen => type == QuestionType.open;

  /// Punkte, die eine Antwort in der Prüfungssimulation einbringt.
  int pointsFor(List<int> answer) => isOpen
      ? (points * (SelfRating.of(answer)?.share ?? 0)).round()
      : (isCorrect(answer) ? points : 0);

  /// Die richtige Antwort in der Schreibweise von [QuestionType].
  List<int> get solutionAnswer => switch (type) {
    QuestionType.single || QuestionType.multiple => correct.toList()..sort(),
    QuestionType.number => [solution],
    QuestionType.order ||
    QuestionType.match => List.generate(options.length, (i) => i),
    QuestionType.open => [SelfRating.solved.index],
  };

  bool isCorrect(Iterable<int> answer) {
    final given = answer.toList();
    switch (type) {
      case QuestionType.single:
      case QuestionType.multiple:
        final set = given.toSet();
        return set.length == correct.length && set.containsAll(correct);
      case QuestionType.number:
        return given.length == 1 && (given.first - solution).abs() <= tolerance;
      case QuestionType.order:
      case QuestionType.match:
        if (given.length != options.length) return false;
        for (var i = 0; i < given.length; i++) {
          if (given[i] != i) return false;
        }
        return true;
      case QuestionType.open:
        return SelfRating.of(given)?.passed ?? false;
    }
  }

  /// Ob die Antwort vollständig genug ist, um sie zu prüfen.
  bool isComplete(List<int> answer) => switch (type) {
    QuestionType.single || QuestionType.multiple => answer.isNotEmpty,
    QuestionType.number || QuestionType.open => answer.length == 1,
    QuestionType.order => answer.length == options.length,
    QuestionType.match =>
      answer.length == options.length && !answer.contains(-1),
  };

  /// Die Anzeige, mit der eine Frage beginnt. [shuffled] ist die gemischte
  /// Reihenfolge der Einträge: Bei einer Reihenfolge-Frage ist sie zugleich
  /// die Ausgangslage, die der Lernende umsortiert.
  List<int> initialAnswer(List<int> shuffled) => switch (type) {
    QuestionType.order => List.of(shuffled),
    QuestionType.match => List.filled(options.length, -1),
    _ => const [],
  };

  /// Beschreibt eine Antwort in Textzeilen, etwa für die Nachlese. Für
  /// Auswahlfragen leer, dort werden die Antwortmöglichkeiten gezeigt.
  List<String> describe(List<int> answer, {required String unassigned}) {
    switch (type) {
      case QuestionType.single:
      case QuestionType.multiple:
      case QuestionType.open:
        return const [];
      case QuestionType.number:
        if (answer.length != 1) return const [];
        return [
          '${formatThousandths(answer.first)}${unit == null ? '' : ' $unit'}',
        ];
      case QuestionType.order:
        return [
          for (final (position, i) in answer.indexed)
            if (i >= 0 && i < options.length) '${position + 1}. ${options[i]}',
        ];
      case QuestionType.match:
        return [
          for (final (left, right) in answer.indexed)
            if (left < lefts.length)
              '${lefts[left]} → ${right >= 0 && right < options.length ? options[right] : unassigned}',
        ];
    }
  }

  factory Question.fromJson(
    Map<String, dynamic> json, {
    required String subjectId,
    required String categoryId,
    required String topicId,
  }) {
    final id = json['id'] as String;
    final explanation = (json['explanation'] as String?)?.trim() ?? '';
    if (explanation.isEmpty && json['type'] != 'open') {
      throw FormatException('Frage $id hat keine Erklärung.');
    }
    final type = switch (json['type']) {
      'single' => QuestionType.single,
      'multiple' => QuestionType.multiple,
      'number' => QuestionType.number,
      'order' => QuestionType.order,
      'match' => QuestionType.match,
      'open' => QuestionType.open,
      final other => throw FormatException(
        'Frage $id: Typ "$other" unbekannt.',
      ),
    };

    var options = const <String>[];
    var correct = const <int>{};
    var lefts = const <String>[];
    var solution = 0;
    var tolerance = 0;
    var modelAnswer = '';
    var keyPoints = const <String>[];
    var points = closedQuestionPoints;
    final hints = <int, String>{};

    switch (type) {
      case QuestionType.single:
      case QuestionType.multiple:
        options = (json['options'] as List).cast<String>();
        correct = (json['correct'] as List).cast<int>().toSet();
        if (options.length < 2) {
          throw FormatException('Frage $id braucht mindestens zwei Antworten.');
        }
        if (correct.isEmpty ||
            correct.any((i) => i < 0 || i >= options.length)) {
          throw FormatException('Frage $id hat ungültige richtige Antworten.');
        }
        if (type == QuestionType.single && correct.length != 1) {
          throw FormatException(
            'Frage $id: "single" braucht genau eine Lösung.',
          );
        }
        (json['hints'] as Map<String, dynamic>?)?.forEach((key, value) {
          final index = int.parse(key);
          if (index < 0 || index >= options.length || correct.contains(index)) {
            throw FormatException(
              'Frage $id: Hinweis $key passt zu keiner falschen Antwort.',
            );
          }
          hints[index] = value as String;
        });
      case QuestionType.number:
        final answer = json['answer'];
        if (answer is! num) {
          throw FormatException('Frage $id: "answer" muss eine Zahl sein.');
        }
        solution = (answer * 1000).round();
        tolerance = (((json['tolerance'] as num?) ?? 0) * 1000).round();
        if (tolerance < 0) {
          throw FormatException('Frage $id: negative Toleranz.');
        }
      case QuestionType.order:
        options = (json['items'] as List).cast<String>();
        if (options.length < 3) {
          throw FormatException('Frage $id braucht mindestens drei Einträge.');
        }
        if (options.toSet().length != options.length) {
          throw FormatException('Frage $id: Einträge sind nicht eindeutig.');
        }
      case QuestionType.match:
        final pairs = (json['pairs'] as List).cast<List>();
        if (pairs.length < 2 || pairs.any((p) => p.length != 2)) {
          throw FormatException('Frage $id braucht mindestens zwei Paare.');
        }
        lefts = [for (final p in pairs) p[0] as String];
        options = [for (final p in pairs) p[1] as String];
        if (lefts.toSet().length != lefts.length ||
            options.toSet().length != options.length) {
          throw FormatException('Frage $id: Paare sind nicht eindeutig.');
        }
      case QuestionType.open:
        modelAnswer = (json['solution'] as String?)?.trim() ?? '';
        if (modelAnswer.isEmpty) {
          throw FormatException('Aufgabe $id hat keine Musterlösung.');
        }
        keyPoints = (json['keyPoints'] as List? ?? const []).cast<String>();
        points = json['points'] as int? ?? 6;
        // Gerade Punktzahlen, damit „teilweise gelöst“ ganze Punkte ergibt.
        if (points < 2 || points.isOdd) {
          throw FormatException(
            'Aufgabe $id: "points" muss gerade und mindestens 2 sein.',
          );
        }
    }

    final image = json['image'] as String?;
    final imageAlt = (json['imageAlt'] as String?)?.trim();
    if (image != null) {
      if (!RegExp(r'^[a-z0-9_\-]+\.(svg|png)$').hasMatch(image)) {
        throw FormatException('Frage $id: Bild "$image" ist kein Dateiname.');
      }
      if (imageAlt == null || imageAlt.isEmpty) {
        throw FormatException('Frage $id: Bild ohne Beschreibung (imageAlt).');
      }
    }

    return Question(
      id: id,
      type: type,
      text: json['question'] as String,
      options: options,
      correct: correct,
      lefts: lefts,
      solution: solution,
      tolerance: tolerance,
      unit: json['unit'] as String?,
      image: image == null ? null : '$questionImageDir$image',
      imageAlt: imageAlt,
      modelAnswer: modelAnswer,
      keyPoints: keyPoints,
      points: points,
      explanation: explanation,
      hints: hints,
      source: json['source'] as String?,
      subjectId: subjectId,
      categoryId: categoryId,
      topicId: topicId,
    );
  }
}

/// Ein Abschnitt des Spickzettels: Formel, Syntax oder Notation. [text] darf
/// `Code` in Backticks enthalten, [code] wird als Block mit fester
/// Zeichenbreite gezeigt.
class SheetSection {
  const SheetSection({required this.title, this.text, this.code});
  final String title;
  final String? text;
  final String? code;

  factory SheetSection.fromJson(Map<String, dynamic> json, String topicId) {
    final title = (json['title'] as String?)?.trim() ?? '';
    final text = json['text'] as String?;
    final code = json['code'] as String?;
    if (title.isEmpty || (text == null && code == null)) {
      throw FormatException(
        'Thema $topicId: Spickzettel-Abschnitt braucht Titel und Inhalt.',
      );
    }
    return SheetSection(title: title, text: text, code: code);
  }
}

class Topic {
  Topic({
    required this.id,
    required this.title,
    required this.questions,
    this.notes = const [],
    this.sheet = const [],
  });
  final String id;
  final String title;
  final List<Question> questions;

  /// Die wichtigsten Merksätze zum Thema.
  final List<String> notes;

  /// Formeln, Syntax und Notation zum Nachschlagen. Bildet zusammen mit
  /// [notes] den Spickzettel des Themas.
  final List<SheetSection> sheet;

  bool get hasCheatSheet => notes.isNotEmpty || sheet.isNotEmpty;
}

class Category {
  Category({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.icon,
    required this.topics,
  });
  final String id;
  final String subjectId;
  final String title;
  final String icon;
  final List<Topic> topics;

  String get key => '$subjectId/$id';
  List<Question> get questions => [for (final t in topics) ...t.questions];
}

class Subject {
  Subject({
    required this.id,
    required this.title,
    required this.short,
    required this.weight,
    required this.examMinutes,
    required this.categories,
  });
  final String id;
  final String title;
  final String short;

  /// Anteil an der Abschlussnote in Prozent.
  final int weight;
  final int examMinutes;
  final List<Category> categories;

  List<Question> get questions => [for (final c in categories) ...c.questions];

  factory Subject.fromJson(Map<String, dynamic> json) {
    final subjectId = json['id'] as String;
    return Subject(
      id: subjectId,
      title: json['title'] as String,
      short: json['short'] as String,
      weight: json['weight'] as int,
      examMinutes: json['examMinutes'] as int,
      categories: [
        for (final c
            in (json['categories'] as List).cast<Map<String, dynamic>>())
          Category(
            id: c['id'] as String,
            subjectId: subjectId,
            title: c['title'] as String,
            icon: c['icon'] as String,
            topics: [
              for (final t
                  in (c['topics'] as List).cast<Map<String, dynamic>>())
                Topic(
                  id: t['id'] as String,
                  title: t['title'] as String,
                  notes: (t['notes'] as List? ?? const []).cast<String>(),
                  sheet: [
                    for (final section
                        in (t['sheet'] as List? ?? const [])
                            .cast<Map<String, dynamic>>())
                      SheetSection.fromJson(section, t['id'] as String),
                  ],
                  questions: [
                    for (final q
                        in (t['questions'] as List)
                            .cast<Map<String, dynamic>>())
                      Question.fromJson(
                        q,
                        subjectId: subjectId,
                        categoryId: c['id'] as String,
                        topicId: t['id'] as String,
                      ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// Alle geladenen Inhalte mit schnellen Nachschlagetabellen.
class Content {
  Content(this.subjects) {
    for (final s in subjects) {
      for (final c in s.categories) {
        _categories[c.key] = c;
        for (final t in c.topics) {
          for (final q in t.questions) {
            if (_questions.containsKey(q.id)) {
              throw FormatException('Fragen-ID ${q.id} ist doppelt vergeben.');
            }
            _questions[q.id] = q;
          }
        }
      }
    }
  }

  final List<Subject> subjects;
  final Map<String, Question> _questions = {};
  final Map<String, Category> _categories = {};

  List<Question> get allQuestions => _questions.values.toList();
  Question? question(String id) => _questions[id];
  Category? category(String key) => _categories[key];
  Subject subject(String id) => subjects.firstWhere((s) => s.id == id);

  Topic topicOf(Question q) =>
      _categories[q.categoryKey]!.topics.firstWhere((t) => t.id == q.topicId);

  /// Schlüssel eines Themas über alle Fächer hinweg.
  static String topicKey(Question q) => '${q.categoryKey}/${q.topicId}';
}
