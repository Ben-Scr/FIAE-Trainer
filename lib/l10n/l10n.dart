/// Zugriff auf die Übersetzungen und sprachabhängige Formatierung.
library;

import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_data.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Delegates für die App-Texte und die Material-Komponenten.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Fest gewählte Sprache oder `null`, wenn die App dem System folgt.
Locale? localeOf(AppLanguage language) => switch (language) {
  AppLanguage.system => null,
  AppLanguage.de => const Locale('de'),
  AppLanguage.en => const Locale('en'),
};

/// Übersetzungen ohne [BuildContext], etwa für Benachrichtigungen. Folgt
/// die App dem System und wird dessen Sprache nicht unterstützt, gilt
/// Deutsch.
AppLocalizations l10nFor(AppLanguage language) => lookupAppLocalizations(
  localeOf(language) ??
      basicLocaleListResolution(
        PlatformDispatcher.instance.locales,
        AppLocalizations.supportedLocales,
      ),
);

String _localeName(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// Kurzes Datum, auf Deutsch etwa 10.12.2026.
String formatDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatCompactDate(date);

/// Wochentag, Tag und Monat, auf Deutsch etwa „Donnerstag, 10. Dezember“.
String formatLongDate(BuildContext context, DateTime date) =>
    DateFormat.MMMMEEEEd(_localeName(context)).format(date);

/// Kurzer Wochentag, auf Deutsch etwa „Mo“.
String weekdayShort(BuildContext context, DateTime date) =>
    DateFormat('ccc', _localeName(context)).format(date);

/// Uhrzeit, auf Deutsch etwa „18:00 Uhr“.
String formatTime(BuildContext context, int hour, int minute) =>
    context.l10n.clockTime(
      time: TimeOfDay(hour: hour, minute: minute).format(context),
    );
