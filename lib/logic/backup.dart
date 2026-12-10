import 'dart:convert';

import '../l10n/app_localizations.dart';
import '../models/app_data.dart';

/// Kennung, an der eine Sicherung dieser App erkannt wird.
const backupMarker = 'fiae_trainer';
const backupVersion = 1;

/// Verpackt alle Nutzerdaten als Text, der sich kopieren und woanders
/// wieder einfügen lässt.
String encodeBackup(AppData data, DateTime now) => jsonEncode({
  'app': backupMarker,
  'version': backupVersion,
  'exportedAt': now.toIso8601String(),
  'data': data.toJson(),
});

/// Inhalt einer gelesenen Sicherung.
class Backup {
  const Backup(this.data, this.exportedAt);
  final AppData data;
  final DateTime? exportedAt;
}

/// Warum ein Text nicht als Sicherung gelesen werden konnte.
enum BackupError {
  empty,
  incomplete,
  foreign,
  newer,
  noData,
  corrupt;

  String message(AppLocalizations l10n) => switch (this) {
    empty => l10n.backupErrorEmpty,
    incomplete => l10n.backupErrorIncomplete,
    foreign => l10n.backupErrorForeign,
    newer => l10n.backupErrorNewer,
    noData => l10n.backupErrorNoData,
    corrupt => l10n.backupErrorCorrupt,
  };
}

class BackupFormatException extends FormatException {
  const BackupFormatException(this.error);
  final BackupError error;

  @override
  String get message => error.name;
}

/// Liest eine Sicherung. Wirft eine [BackupFormatException], wenn der Text
/// keine gültige Sicherung ist.
Backup decodeBackup(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) {
    throw const BackupFormatException(BackupError.empty);
  }
  final Object? json;
  try {
    json = jsonDecode(trimmed);
  } on FormatException {
    throw const BackupFormatException(BackupError.incomplete);
  }
  if (json is! Map<String, dynamic> || json['app'] != backupMarker) {
    throw const BackupFormatException(BackupError.foreign);
  }
  final version = json['version'];
  if (version is! int || version > backupVersion) {
    throw const BackupFormatException(BackupError.newer);
  }
  final data = json['data'];
  if (data is! Map<String, dynamic>) {
    throw const BackupFormatException(BackupError.noData);
  }
  try {
    return Backup(
      AppData.fromJson(data),
      DateTime.tryParse(json['exportedAt'] as String? ?? ''),
    );
  } on Object {
    throw const BackupFormatException(BackupError.corrupt);
  }
}
