import 'dart:convert';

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

/// Liest eine Sicherung. Wirft eine [FormatException] mit einer für
/// Menschen lesbaren Meldung, wenn der Text keine gültige Sicherung ist.
Backup decodeBackup(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Das Feld ist leer.');
  }
  final Object? json;
  try {
    json = jsonDecode(trimmed);
  } on FormatException {
    throw const FormatException(
      'Der Text ist keine vollständige Sicherung. Wurde er ganz kopiert?',
    );
  }
  if (json is! Map<String, dynamic> || json['app'] != backupMarker) {
    throw const FormatException(
      'Der Text stammt nicht aus einer Sicherung von FIAE Trainer.',
    );
  }
  final version = json['version'];
  if (version is! int || version > backupVersion) {
    throw const FormatException(
      'Die Sicherung stammt aus einer neueren Version der App.',
    );
  }
  final data = json['data'];
  if (data is! Map<String, dynamic>) {
    throw const FormatException('Die Sicherung enthält keine Daten.');
  }
  try {
    return Backup(
      AppData.fromJson(data),
      DateTime.tryParse(json['exportedAt'] as String? ?? ''),
    );
  } on Object {
    throw const FormatException('Die Daten der Sicherung sind beschädigt.');
  }
}
