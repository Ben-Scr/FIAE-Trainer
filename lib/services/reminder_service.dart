import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../logic/stats.dart';
import '../models/app_data.dart';

/// Ein geplanter Erinnerungstermin.
class PlannedReminder {
  const PlannedReminder(this.when, this.title, this.body);
  final DateTime when;
  final String title;
  final String body;
}

/// Berechnet die Erinnerungen der nächsten [days] Tage.
///
/// Heute entfällt die Erinnerung, wenn das Tagesziel schon erreicht ist oder
/// die Uhrzeit bereits vorbei ist. Die Termine werden einzeln geplant und bei
/// jedem App-Start erneuert. So lässt sich der heutige Tag überspringen, und
/// wer die App länger nicht öffnet, wird nicht endlos erinnert.
List<PlannedReminder> planReminders({
  required Settings settings,
  required bool goalReachedToday,
  required int streak,
  required DateTime now,
  required AppLocalizations l10n,
  int days = 14,
}) {
  if (!settings.reminderEnabled) return const [];
  final result = <PlannedReminder>[];
  for (var offset = 0; offset < days; offset++) {
    final when = DateTime(
      now.year,
      now.month,
      now.day + offset,
      settings.reminderHour,
      settings.reminderMinute,
    );
    if (!when.isAfter(now)) continue;
    if (offset == 0 && goalReachedToday) continue;
    // Nur die Erinnerungen für heute und morgen können sich auf die laufende
    // Streak beziehen, danach wäre sie ohne Lernen ohnehin gerissen.
    final streakAtRisk = streak >= 3 && offset <= (goalReachedToday ? 1 : 0);
    result.add(
      PlannedReminder(
        when,
        streakAtRisk
            ? l10n.reminderStreakTitle(streak: streak)
            : l10n.reminderDefaultTitle,
        streakAtRisk
            ? l10n.reminderStreakBody(n: streakGoalAnswers)
            : l10n.reminderDefaultBody,
      ),
    );
  }
  return result;
}

abstract class ReminderService {
  /// Ob das Gerät lokale Benachrichtigungen unterstützt.
  bool get supported;
  Future<void> init();

  /// Fragt die Berechtigung an. Liefert `false`, wenn sie verweigert wurde.
  Future<bool> requestPermission();

  /// Ersetzt alle geplanten Erinnerungen durch [reminders]. [l10n] liefert
  /// die Bezeichnung des Benachrichtigungskanals.
  Future<void> schedule(List<PlannedReminder> reminders, AppLocalizations l10n);
}

class NoopReminderService implements ReminderService {
  @override
  bool get supported => false;
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> schedule(
    List<PlannedReminder> reminders,
    AppLocalizations l10n,
  ) async {}
}

class LocalReminderService implements ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _baseId = 100;
  static const _slots = 14;

  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> init() async {
    if (!supported || _ready) return;
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // Unbekannte Zeitzone: UTC bleibt als Rückfall eingestellt.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Die Berechtigung wird erst beim Einschalten in den Einstellungen
        // abgefragt, nicht beim App-Start.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!supported) return false;
    await init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  @override
  Future<void> schedule(
    List<PlannedReminder> reminders,
    AppLocalizations l10n,
  ) async {
    if (!supported) return;
    await init();
    for (var i = 0; i < _slots; i++) {
      await _plugin.cancel(id: _baseId + i);
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'lern_erinnerung',
        l10n.studyReminder,
        channelDescription: l10n.reminderChannelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (var i = 0; i < reminders.length && i < _slots; i++) {
      final r = reminders[i];
      await _plugin.zonedSchedule(
        id: _baseId + i,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.when, tz.local),
        notificationDetails: details,
        // Ungenaue Zustellung genügt und braucht keine Sonderberechtigung.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
