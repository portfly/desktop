import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../platform/data_folder.dart';

abstract interface class KeyValueStore {
  Map<String, Object?>? readJson(String key);
  Future<void> writeJson(String key, Map<String, Object?>? value);
  String? readString(String key);
  Future<void> writeString(String key, String? value);
}

class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore(this._prefs);

  static Future<PrefsKeyValueStore> create() async {
    await useWindowsDataFolder();
    return PrefsKeyValueStore(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  @override
  Map<String, Object?>? readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as Map).cast<String, Object?>();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, Object?>? value) => value == null ? _prefs.remove(key) : _prefs.setString(key, jsonEncode(value));

  @override
  String? readString(String key) => _prefs.getString(key);

  @override
  Future<void> writeString(String key, String? value) => value == null ? _prefs.remove(key) : _prefs.setString(key, value);
}

class MemoryKeyValueStore implements KeyValueStore {
  MemoryKeyValueStore([Map<String, Object?>? initial]) : _data = {...?initial};

  final Map<String, Object?> _data;

  @override
  Map<String, Object?>? readJson(String key) => (_data[key] as Map?)?.cast<String, Object?>();

  @override
  Future<void> writeJson(String key, Map<String, Object?>? value) async => value == null ? _data.remove(key) : _data[key] = value;

  @override
  String? readString(String key) => _data[key] as String?;

  @override
  Future<void> writeString(String key, String? value) async => value == null ? _data.remove(key) : _data[key] = value;
}
