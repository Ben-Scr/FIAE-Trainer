import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_data.dart';

/// Speichert die Nutzerdaten lokal auf dem Gerät.
abstract class Storage {
  Future<AppData> load();
  Future<void> save(AppData data);
}

class PrefsStorage implements Storage {
  PrefsStorage(this._prefs);

  static const _key = 'fiae_trainer_data_v1';
  final SharedPreferences _prefs;

  @override
  Future<AppData> load() async {
    final raw = _prefs.getString(_key);
    // Erster Start: Die Ersteinrichtung steht noch aus.
    if (raw == null) {
      return const AppData(settings: Settings(onboarded: false));
    }
    try {
      return AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // Unlesbare Daten sichern statt überschreiben, dann leer starten.
      await _prefs.setString('${_key}_defekt', raw);
      return const AppData();
    }
  }

  @override
  Future<void> save(AppData data) =>
      _prefs.setString(_key, jsonEncode(data.toJson()));
}

/// Für Tests: hält die Daten nur im Speicher.
class MemoryStorage implements Storage {
  MemoryStorage([this.data = const AppData()]);
  AppData data;

  @override
  Future<AppData> load() async => data;

  @override
  Future<void> save(AppData data) async => this.data = data;
}
