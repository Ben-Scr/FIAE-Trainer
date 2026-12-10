/// Spaced Repetition nach FSRS (Free Spaced Repetition Scheduler, Version 4.5).
///
/// Für jede Frage werden Stabilität (wie viele Tage hält die Erinnerung) und
/// Schwierigkeit (1 bis 10) geführt und nach jeder Antwort neu berechnet.
/// Die nächste Abfrage fällt auf den Tag, an dem die Abrufwahrscheinlichkeit
/// voraussichtlich auf [Fsrs.requestRetention] gesunken ist.
library;

import 'dart:math' as math;

enum Rating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const Rating(this.value);
  final int value;
}

/// Lernstand einer einzelnen Frage.
class CardState {
  const CardState({
    required this.stability,
    required this.difficulty,
    required this.due,
    required this.lastReview,
    required this.reps,
    required this.lapses,
  });

  final double stability;
  final double difficulty;
  final DateTime due;
  final DateTime lastReview;
  final int reps;
  final int lapses;

  Map<String, dynamic> toJson() => {
    's': stability,
    'd': difficulty,
    'due': due.millisecondsSinceEpoch,
    'last': lastReview.millisecondsSinceEpoch,
    'reps': reps,
    'lapses': lapses,
  };

  factory CardState.fromJson(Map<String, dynamic> json) => CardState(
    stability: (json['s'] as num).toDouble(),
    difficulty: (json['d'] as num).toDouble(),
    due: DateTime.fromMillisecondsSinceEpoch(json['due'] as int),
    lastReview: DateTime.fromMillisecondsSinceEpoch(json['last'] as int),
    reps: json['reps'] as int,
    lapses: json['lapses'] as int,
  );
}

DateTime startOfDay(DateTime t) => DateTime(t.year, t.month, t.day);

/// Ganze Kalendertage zwischen zwei Zeitpunkten (unabhängig von Sommerzeit).
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

class Fsrs {
  const Fsrs({this.requestRetention = 0.9, this.maximumIntervalDays = 365});

  /// Angestrebte Abrufwahrscheinlichkeit zum Zeitpunkt der Wiederholung.
  final double requestRetention;
  final int maximumIntervalDays;

  /// Standardparameter von FSRS-4.5.
  static const List<double> w = [
    0.4872,
    1.4003,
    3.7145,
    13.8206,
    5.1618,
    1.2298,
    0.8975,
    0.031,
    1.6474,
    0.1367,
    1.0461,
    2.1072,
    0.0793,
    0.3246,
    1.587,
    0.2272,
    2.8755,
  ];

  static const double _decay = -0.5;
  static const double _factor = 19 / 81;

  /// Wahrscheinlichkeit, die Antwort nach [elapsedDays] Tagen noch zu wissen.
  static double retrievabilityFor(double stability, int elapsedDays) {
    final t = math.max(0, elapsedDays);
    return math.pow(1 + _factor * t / stability, _decay).toDouble();
  }

  double retrievability(CardState card, DateTime now) =>
      retrievabilityFor(card.stability, daysBetween(card.lastReview, now));

  /// Abstand in Tagen, nach dem die Abrufwahrscheinlichkeit auf
  /// [requestRetention] gefallen ist.
  int intervalDays(double stability) {
    final raw =
        stability / _factor * (math.pow(requestRetention, 1 / _decay) - 1);
    return raw.round().clamp(1, maximumIntervalDays);
  }

  /// Berechnet den neuen Lernstand nach einer Antwort.
  ///
  /// [card] ist `null`, wenn die Frage zum ersten Mal beantwortet wird.
  /// Mit [examDate] wird der Abstand so begrenzt, dass die Frage vor der
  /// Prüfung noch einmal fällig wird.
  CardState review(
    CardState? card,
    Rating rating,
    DateTime now, {
    DateTime? examDate,
  }) {
    final double stability;
    final double difficulty;

    if (card == null) {
      stability = _initialStability(rating);
      difficulty = _initialDifficulty(rating);
    } else {
      final r = retrievability(card, now);
      difficulty = _nextDifficulty(card.difficulty, rating);
      stability = rating == Rating.again
          ? _stabilityAfterForgetting(card.difficulty, card.stability, r)
          : _stabilityAfterRecall(card.difficulty, card.stability, r, rating);
    }

    // DateTime normalisiert überlaufende Tage selbst, auch über Sommerzeit.
    var due = DateTime(now.year, now.month, now.day + intervalDays(stability));

    if (examDate != null) {
      final lastChance = DateTime(
        examDate.year,
        examDate.month,
        examDate.day - 1,
      );
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      if (due.isAfter(lastChance) && !lastChance.isBefore(tomorrow)) {
        due = lastChance;
      }
    }

    return CardState(
      stability: stability,
      difficulty: difficulty,
      due: due,
      lastReview: now,
      reps: (card?.reps ?? 0) + 1,
      lapses: (card?.lapses ?? 0) + (rating == Rating.again ? 1 : 0),
    );
  }

  double _initialStability(Rating g) => math.max(w[g.value - 1], 0.1);

  double _initialDifficulty(Rating g) =>
      (w[4] - (g.value - 3) * w[5]).clamp(1.0, 10.0);

  double _nextDifficulty(double d, Rating g) {
    final next = d - w[6] * (g.value - 3);
    // Mean Reversion: zieht die Schwierigkeit langsam zum Ausgangswert zurück.
    final reverted = w[7] * _initialDifficulty(Rating.good) + (1 - w[7]) * next;
    return reverted.clamp(1.0, 10.0);
  }

  double _stabilityAfterRecall(double d, double s, double r, Rating g) {
    final hardPenalty = g == Rating.hard ? w[15] : 1.0;
    final easyBonus = g == Rating.easy ? w[16] : 1.0;
    final growth =
        math.exp(w[8]) *
        (11 - d) *
        math.pow(s, -w[9]) *
        (math.exp(w[10] * (1 - r)) - 1) *
        hardPenalty *
        easyBonus;
    return s * (1 + growth);
  }

  double _stabilityAfterForgetting(double d, double s, double r) {
    final next =
        w[11] *
        math.pow(d, -w[12]) *
        (math.pow(s + 1, w[13]) - 1) *
        math.exp(w[14] * (1 - r));
    return next.clamp(0.1, s).toDouble();
  }
}
