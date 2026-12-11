import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../logic/session.dart';
import '../logic/stats.dart';
import '../models/app_data.dart';
import '../models/content.dart';

/// So viele Tage im Voraus kennt das Widget seinen Stand, ohne dass die App
/// geöffnet wird.
const int widgetForecastDays = 14;

/// Was das Widget an einem Tag zeigt.
class WidgetDay {
  const WidgetDay({
    required this.streak,
    required this.streakLabel,
    required this.dueLabel,
    required this.goalReached,
  });

  final int streak;

  /// Zeile unter der Zahl, etwa „Tage in Folge“.
  final String streakLabel;

  /// Zeile zu den fälligen Fragen, etwa „12 Fragen fällig“.
  final String dueLabel;

  /// Ob das Tagesziel erreicht ist. Dann brennt die Flamme.
  final bool goalReached;

  Map<String, dynamic> toJson() => {
    'streak': streak,
    'streakLabel': streakLabel,
    'due': dueLabel,
    'goal': goalReached,
  };
}

/// Stand des Widgets für heute und die folgenden Tage.
///
/// Das Widget läuft ohne die App und kann Streak und fällige Fragen nicht
/// selbst berechnen. Deshalb bekommt es eine Vorschau mit: Sie sagt für
/// jeden Tag, was gilt, falls bis dahin nicht mehr gelernt wird. Nach jedem
/// Lernen ersetzt die App die Vorschau durch eine neue.
Map<String, WidgetDay> buildWidgetForecast({
  required Content content,
  required AppData data,
  required DateTime now,
  required AppLocalizations l10n,
  int days = widgetForecastDays,
}) {
  final forecast = <String, WidgetDay>{};
  for (var offset = 0; offset < days; offset++) {
    // Mittags, damit die Zeitumstellung den Kalendertag nicht verschiebt.
    final day = offset == 0
        ? now
        : DateTime(now.year, now.month, now.day + offset, 12);
    final streak = currentStreak(data.days, day);
    final due = dueCount(content, data, day);
    forecast[dayKey(day)] = WidgetDay(
      streak: streak,
      streakLabel: l10n.widgetStreakLabel(n: streak),
      dueLabel: l10n.widgetDue(n: due),
      goalReached: dayGoalReached(data.days[dayKey(day)]),
    );
  }
  return forecast;
}

/// Verbindung zum Homescreen-Widget (nur Android).
abstract class HomeWidgetService {
  /// Ob es auf diesem Gerät ein Widget gibt.
  bool get supported;

  /// Übergibt dem Widget den Stand der nächsten Tage. [fallback] zeigt es,
  /// wenn die Vorschau abgelaufen ist.
  Future<void> update(Map<String, WidgetDay> forecast, WidgetDay fallback);

  /// Ob der Startbildschirm das Anheften aus der App heraus anbietet.
  Future<bool> canPin();

  /// Bittet den Startbildschirm, das Widget hinzuzufügen.
  Future<void> requestPin();
}

class NoopHomeWidgetService implements HomeWidgetService {
  @override
  bool get supported => false;
  @override
  Future<void> update(
    Map<String, WidgetDay> forecast,
    WidgetDay fallback,
  ) async {}
  @override
  Future<bool> canPin() async => false;
  @override
  Future<void> requestPin() async {}
}

/// Spricht über einen Kanal mit MainActivity.kt, die die Daten ablegt und
/// das Widget neu zeichnet.
class AndroidHomeWidgetService implements HomeWidgetService {
  static const _channel = MethodChannel('de.fiaetrainer.fiae_trainer/widget');

  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> update(
    Map<String, WidgetDay> forecast,
    WidgetDay fallback,
  ) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('update', {
        'forecast': jsonEncode({
          for (final e in forecast.entries) e.key: e.value.toJson(),
        }),
        'fallback': jsonEncode(fallback.toJson()),
      });
    } on Object catch (error) {
      // Das Widget ist Beiwerk: Ein Fehler hier darf das Lernen nicht stören.
      debugPrint('Widget konnte nicht aktualisiert werden: $error');
    }
  }

  @override
  Future<bool> canPin() async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('canPin') ?? false;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> requestPin() async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('pin');
    } on Object catch (error) {
      debugPrint('Widget konnte nicht angeheftet werden: $error');
    }
  }
}
