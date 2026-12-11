/// Zusammenstellung von Lernsitzungen und Testprüfungen.
library;

import 'dart:math' as math;

import '../l10n/app_localizations.dart';
import '../models/app_data.dart';
import '../models/content.dart';
import 'fsrs.dart';
import 'stats.dart';

/// Besondere Quellen einer Lernsitzung neben Fach, Kategorie und Thema.
enum ScopeKind {
  /// Fragen nach Fach, Kategorie, Thema oder einzelner Frage.
  content,

  /// Nur Fragen aus der Fehlerliste.
  mistakes,

  /// Nur Fragen mit Lesezeichen.
  bookmarks,

  /// Die schwächsten Themen, siehe [weakestTopics].
  weakest,
}

/// Welche Fragen in Frage kommen: alles, ein Fach, eine Kategorie oder ein Thema.
class Scope {
  const Scope({this.subjectId, this.categoryId, this.topicId, this.questionId})
    : kind = ScopeKind.content;
  const Scope.all() : this();

  const Scope._special(this.kind)
    : subjectId = null,
      categoryId = null,
      topicId = null,
      questionId = null;

  /// Nur Fragen aus der Fehlerliste.
  const Scope.mistakes() : this._special(ScopeKind.mistakes);

  /// Nur Fragen aus der Merkliste.
  const Scope.bookmarks() : this._special(ScopeKind.bookmarks);

  /// Schwächen-Training: die Themen mit dem schwächsten Lernstand.
  const Scope.weakest() : this._special(ScopeKind.weakest);

  final ScopeKind kind;

  bool get mistakesOnly => kind == ScopeKind.mistakes;

  final String? subjectId;
  final String? categoryId;
  final String? topicId;

  /// Genau eine Frage, etwa aus der Fragenliste eines Themas heraus.
  final String? questionId;

  bool get isAll => subjectId == null && kind == ScopeKind.content;

  bool contains(Question q) =>
      (subjectId == null || q.subjectId == subjectId) &&
      (categoryId == null || q.categoryId == categoryId) &&
      (topicId == null || q.topicId == topicId) &&
      (questionId == null || q.id == questionId);

  String title(Content content, AppLocalizations l10n) {
    switch (kind) {
      case ScopeKind.mistakes:
        return l10n.mistakesTitle;
      case ScopeKind.bookmarks:
        return l10n.bookmarksTitle;
      case ScopeKind.weakest:
        return l10n.weakTrainingTitle;
      case ScopeKind.content:
    }
    if (subjectId == null) return l10n.dueToday;
    final subject = content.subject(subjectId!);
    if (categoryId == null) return subject.short;
    final category = content.category('$subjectId/$categoryId')!;
    if (topicId == null) return category.title;
    return category.topics.firstWhere((t) => t.id == topicId).title;
  }
}

const int defaultSessionSize = 10;

/// So oft muss eine falsch beantwortete Frage danach richtig beantwortet
/// werden, bis sie die Fehlerliste verlässt.
const int mistakeClearCount = 2;

/// Führt die Fehlerliste nach einer Antwort fort: Eine falsche Antwort nimmt
/// die Frage auf (oder setzt sie zurück), eine richtige zählt herunter.
Map<String, int> trackMistake(
  Map<String, int> mistakes,
  String questionId, {
  required bool correct,
}) {
  if (!correct) return {...mistakes, questionId: mistakeClearCount};
  final left = mistakes[questionId];
  if (left == null) return mistakes;
  final next = {...mistakes};
  if (left <= 1) {
    next.remove(questionId);
  } else {
    next[questionId] = left - 1;
  }
  return next;
}

/// Die Fragen der Fehlerliste in der Reihenfolge der Fächer.
List<Question> mistakeQuestions(Content content, AppData data) => [
  for (final q in content.allQuestions)
    if (data.mistakes.containsKey(q.id)) q,
];

/// Die Fragen der Merkliste in der Reihenfolge der Fächer.
List<Question> bookmarkedQuestions(Content content, AppData data) => [
  for (final q in content.allQuestions)
    if (data.bookmarks.contains(q.id)) q,
];

/// Fragen mit Lesezeichen oder eigener Notiz, in der Reihenfolge der Fächer.
List<Question> savedQuestions(Content content, AppData data) => [
  for (final q in content.allQuestions)
    if (data.bookmarks.contains(q.id) || data.notes.containsKey(q.id)) q,
];

const int maxDueSessionSize = 20;

/// Höchstzahl der Fragen einer Runde Schwächen-Training.
const int weakSessionSize = 15;

/// Wie sicher eine schon beantwortete Frage sitzt, 0 bis 1. Eine Frage auf
/// der Fehlerliste zählt als nicht gekonnt, sonst wächst der Wert mit der
/// Stabilität der Erinnerung.
double questionStrength(Question q, AppData data) {
  if (data.mistakes.containsKey(q.id)) return 0;
  final card = data.cards[q.id];
  if (card == null) return 0;
  return math.min(1, card.stability / secureStabilityDays);
}

/// Fragen einer Runde Schwächen-Training: zuerst, was am schlechtesten sitzt,
/// danach noch unbekannte Fragen derselben Themen.
List<Question> _buildWeakSession(
  Content content,
  AppData data,
  DateTime now,
  math.Random rng,
) {
  final seen = <Question>[];
  final fresh = <Question>[];
  for (final weak in weakestTopics(content, data.cards, now)) {
    for (final q in weak.topic.questions) {
      (data.cards.containsKey(q.id) ? seen : fresh).add(q);
    }
  }
  seen.shuffle(rng);
  fresh.shuffle(rng);
  // Stabile Sortierung über den Index, damit gleich starke Fragen gemischt
  // bleiben.
  final strengths = {for (final q in seen) q.id: questionStrength(q, data)};
  final order = [for (var i = 0; i < seen.length; i++) i]
    ..sort((a, b) {
      final byStrength = strengths[seen[a].id]!.compareTo(
        strengths[seen[b].id]!,
      );
      return byStrength != 0 ? byStrength : a.compareTo(b);
    });
  return [
    for (final i in order) seen[i],
    ...fresh,
  ].take(weakSessionSize).toList();
}

bool isDue(CardState card, DateTime now) => !card.due.isAfter(now);

/// Anzahl der Fragen, die heute im Modus „Heute fällig“ anstehen:
/// fällige Wiederholungen plus das restliche Tageskontingent neuer Fragen.
int dueCount(Content content, AppData data, DateTime now) {
  var due = 0;
  var fresh = 0;
  for (final q in content.allQuestions) {
    final card = data.cards[q.id];
    if (card == null) {
      fresh++;
    } else if (isDue(card, now)) {
      due++;
    }
  }
  return due + math.min(fresh, _newQuota(data, now));
}

int _newQuota(AppData data, DateTime now) {
  final introduced = data.days[dayKey(now)]?.newCards ?? 0;
  return math.max(0, data.settings.newPerDay - introduced);
}

/// Stellt die Fragen einer Lernsitzung zusammen.
///
/// Fällige Fragen kommen zuerst, sortiert nach Abrufwahrscheinlichkeit: was
/// am ehesten vergessen wird, steht vorn. Danach folgen neue Fragen. Zum
/// Schluss werden die Themen gemischt, damit nicht blockweise gelernt wird.
///
/// Ohne Einschränkung ([Scope.all]) gilt das Tageslimit für neue Fragen.
/// Beim gezielten Üben eines Fachs oder Themas wird die Sitzung mit neuen
/// und danach mit den schwächsten bekannten Fragen aufgefüllt.
List<Question> buildSession({
  required Content content,
  required AppData data,
  required Scope scope,
  required DateTime now,
  Fsrs fsrs = const Fsrs(),
  math.Random? random,
}) {
  final rng = random ?? math.Random();
  switch (scope.kind) {
    case ScopeKind.mistakes:
    case ScopeKind.bookmarks:
      final open =
          (scope.mistakesOnly
                ? mistakeQuestions(content, data)
                : bookmarkedQuestions(content, data))
            ..shuffle(rng);
      return interleave(
        open.take(maxDueSessionSize).toList(),
        Content.topicKey,
      );
    case ScopeKind.weakest:
      return interleave(
        _buildWeakSession(content, data, now, rng),
        Content.topicKey,
      );
    case ScopeKind.content:
  }
  final pool = content.allQuestions.where(scope.contains).toList();

  final due = <Question>[];
  final fresh = <Question>[];
  final later = <Question>[];
  for (final q in pool) {
    final card = data.cards[q.id];
    if (card == null) {
      fresh.add(q);
    } else if (isDue(card, now)) {
      due.add(q);
    } else {
      later.add(q);
    }
  }

  double recall(Question q) => fsrs.retrievability(data.cards[q.id]!, now);
  due.sort((a, b) => recall(a).compareTo(recall(b)));
  later.sort((a, b) => recall(a).compareTo(recall(b)));
  fresh.shuffle(rng);

  final List<Question> picked;
  if (scope.isAll) {
    picked = [
      ...due.take(maxDueSessionSize),
      ...fresh.take(
        math.min(
          _newQuota(data, now),
          math.max(0, maxDueSessionSize - due.length),
        ),
      ),
    ];
  } else {
    picked = [...due, ...fresh, ...later].take(defaultSessionSize).toList();
  }
  return interleave(picked, (q) => '${q.subjectId}/${q.topicId}');
}

/// Gemischte Anzeige-Reihenfolge der Einträge einer Frage. Bei einer
/// Reihenfolge-Frage ist das Ergebnis nie schon die richtige Lösung.
List<int> shuffledOrder(Question q, math.Random random) {
  final order = List.generate(q.options.length, (i) => i)..shuffle(random);
  if (q.type == QuestionType.order && q.isCorrect(order)) {
    // Die ersten beiden tauschen genügt, um die Lösung zu verlassen.
    final first = order[0];
    order[0] = order[1];
    order[1] = first;
  }
  return order;
}

/// Ordnet so um, dass möglichst nie zwei Einträge mit demselben Schlüssel
/// direkt aufeinander folgen. Die ursprüngliche Reihenfolge bleibt dabei so
/// weit wie möglich erhalten.
List<T> interleave<T>(List<T> items, String Function(T) keyOf) {
  final rest = List<T>.of(items);
  final result = <T>[];
  String? last;
  while (rest.isNotEmpty) {
    var index = rest.indexWhere((e) => keyOf(e) != last);
    if (index < 0) index = 0;
    final next = rest.removeAt(index);
    result.add(next);
    last = keyOf(next);
  }
  return result;
}

/// Zieht die Fragen einer Testprüfung so, dass alle Kategorien anteilig
/// vertreten sind.
List<Question> buildExam({
  required Content content,
  required String? subjectId,
  required int count,
  math.Random? random,
}) {
  final rng = random ?? math.Random();
  final byCategory = <String, List<Question>>{};
  for (final q in content.allQuestions) {
    if (subjectId != null && q.subjectId != subjectId) continue;
    // Offene Aufgaben brauchen mehr als die eine Minute je Frage, sie kommen
    // nur in der Prüfungssimulation vor.
    if (q.isOpen) continue;
    byCategory.putIfAbsent(q.categoryKey, () => []).add(q);
  }
  for (final list in byCategory.values) {
    list.shuffle(rng);
  }
  // Reihum aus jeder Kategorie eine Frage nehmen, bis die Anzahl erreicht ist.
  final keys = byCategory.keys.toList()..shuffle(rng);
  final picked = <Question>[];
  var progressed = true;
  while (picked.length < count && progressed) {
    progressed = false;
    for (final key in keys) {
      final list = byCategory[key]!;
      if (list.isEmpty) continue;
      picked.add(list.removeLast());
      progressed = true;
      if (picked.length == count) break;
    }
  }
  return picked..shuffle(rng);
}

/// Punkte einer Prüfungssimulation, wie in der schriftlichen Prüfung.
const int simulationPoints = 100;

/// So viele der [simulationPoints] entfallen höchstens auf offene Aufgaben.
const int simulationOpenPoints = 60;

/// Stellt eine Prüfungssimulation für ein Fach zusammen: zuerst offene
/// Aufgaben aus möglichst vielen Kategorien, danach geschlossene Fragen, bis
/// [simulationPoints] erreicht sind.
List<Question> buildSimulation({
  required Content content,
  required String subjectId,
  math.Random? random,
}) {
  final rng = random ?? math.Random();
  final byCategory = <String, List<Question>>{};
  for (final q in content.subject(subjectId).questions) {
    if (q.isOpen) byCategory.putIfAbsent(q.categoryKey, () => []).add(q);
  }
  for (final list in byCategory.values) {
    list.shuffle(rng);
  }
  final keys = byCategory.keys.toList()..shuffle(rng);
  final open = <Question>[];
  var points = 0;
  var progressed = true;
  while (progressed) {
    progressed = false;
    for (final key in keys) {
      final list = byCategory[key]!;
      // Die erste Aufgabe der Kategorie, die noch in den Rahmen passt.
      final index = list.indexWhere(
        (q) => points + q.points <= simulationOpenPoints,
      );
      if (index < 0) continue;
      final q = list.removeAt(index);
      open.add(q);
      points += q.points;
      progressed = true;
    }
  }
  final closed = buildExam(
    content: content,
    subjectId: subjectId,
    count: (simulationPoints - points) ~/ closedQuestionPoints,
    random: rng,
  );
  return [...open, ...closed];
}

/// Misst die aktive Zeit an einer Frage. Pausiert, wenn die App in den
/// Hintergrund geht, und zählt höchstens [maxSecondsPerQuestion].
class QuestionTimer {
  QuestionTimer({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DateTime? _runningSince;
  Duration _elapsed = Duration.zero;
  int _taken = 0;

  void start() {
    _elapsed = Duration.zero;
    _taken = 0;
    _runningSince = _clock();
  }

  void pause() {
    final since = _runningSince;
    if (since == null) return;
    _elapsed += _clock().difference(since);
    _runningSince = null;
  }

  void resume() => _runningSince ??= _clock();

  /// Liefert die seit dem letzten Aufruf dazugekommenen Sekunden. Über alle
  /// Aufrufe einer Frage hinweg nie mehr als [max].
  int takeSeconds({int max = maxSecondsPerQuestion}) {
    final since = _runningSince;
    final total =
        _elapsed + (since == null ? Duration.zero : _clock().difference(since));
    final capped = math.min(total.inSeconds, max);
    final delta = math.max(0, capped - _taken);
    _taken = capped;
    return delta;
  }
}
