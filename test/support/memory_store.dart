import 'package:portfly_app/core/storage/key_value_store.dart';

class MemoryStore implements KeyValueStore {
  final Map<String, Map<String, Object?>> json = {};
  final Map<String, String> strings = {};

  @override
  Map<String, Object?>? readJson(String key) => json[key];

  @override
  Future<void> writeJson(String key, Map<String, Object?>? value) async {
    if (value == null) {
      json.remove(key);
    } else {
      json[key] = value;
    }
  }

  @override
  String? readString(String key) => strings[key];

  @override
  Future<void> writeString(String key, String? value) async {
    if (value == null) {
      strings.remove(key);
    } else {
      strings[key] = value;
    }
  }
}
