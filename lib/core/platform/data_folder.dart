import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

const _folderName = 'Portfly';
const _oldFolder = ['me.portfly', 'Portfly'];
const _fileName = 'shared_preferences.json';
const _prefix = 'flutter.';

/// Windows'da ma'lumotlar %APPDATA%\Portfly papkasida turadi. 1.0.7 gacha ular %APPDATA%\me.portfly\Portfly da edi va birinchi ochilishda ko'chiriladi.
Future<void> useWindowsDataFolder() async {
  if (defaultTargetPlatform != TargetPlatform.windows) return;
  final appData = Platform.environment['APPDATA'];
  if (appData == null || appData.isEmpty) return;
  final folder = Directory(path.join(appData, _folderName));
  final old = Directory(path.joinAll([appData, ..._oldFolder]));
  try {
    await moveDataFolder(old, folder);
  } catch (e) {
    debugPrint('Data folder: $e');
  }
  final moved = !File(path.join(old.path, _fileName)).existsSync() || File(path.join(folder.path, _fileName)).existsSync();
  SharedPreferencesStorePlatform.instance = FilePreferencesStore(File(path.join((moved ? folder : old).path, _fileName)));
}

/// Eski papkadagi fayllarni yangisiga ko'chiradi (yangisida bor fayllar ustidan yozilmaydi) va eski papkani o'chiradi.
Future<void> moveDataFolder(Directory old, Directory folder) async {
  if (!old.existsSync()) return;
  if (!folder.existsSync()) {
    await folder.parent.create(recursive: true);
    await old.rename(folder.path);
  } else {
    await for (final entity in old.list(recursive: true)) {
      final target = path.join(folder.path, path.relative(entity.path, from: old.path));
      if (entity is Directory) {
        await Directory(target).create(recursive: true);
      } else if (entity is File && !File(target).existsSync()) {
        await File(target).parent.create(recursive: true);
        await entity.copy(target);
      }
    }
    await old.delete(recursive: true);
  }
  final parent = old.parent;
  if (parent.existsSync() && parent.listSync().isEmpty) await parent.delete();
}

/// shared_preferences_windows bilan bir xil JSON fayl, faqat papkasini ilova o'zi tanlaydi.
class FilePreferencesStore extends SharedPreferencesStorePlatform {
  FilePreferencesStore(this.file);

  final File file;
  Map<String, Object>? _values;

  Future<Map<String, Object>> _read() async {
    final cached = _values;
    if (cached != null) return cached;
    final values = <String, Object>{};
    try {
      if (file.existsSync()) {
        final data = jsonDecode(await file.readAsString());
        if (data is Map) {
          for (final MapEntry(:key, :value) in data.entries) {
            if (value == null) continue;
            values['$key'] = value is List
                ? [
                    for (final item in value)
                      if (item is String) item,
                  ]
                : value as Object;
          }
        }
      }
    } catch (e) {
      debugPrint('Preferences: $e');
    }
    return _values = values;
  }

  Future<bool> _write(Map<String, Object> values) async {
    try {
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(values));
      return true;
    } catch (e) {
      debugPrint('Preferences: $e');
      return false;
    }
  }

  bool _matches(PreferencesFilter filter, String key) => key.startsWith(filter.prefix) && (filter.allowList?.contains(key) ?? true);

  @override
  Future<bool> clear() => clearWithParameters(ClearParameters(filter: PreferencesFilter(prefix: _prefix)));

  @override
  Future<bool> clearWithPrefix(String prefix) => clearWithParameters(ClearParameters(filter: PreferencesFilter(prefix: prefix)));

  @override
  Future<bool> clearWithParameters(ClearParameters parameters) async {
    final values = await _read();
    values.removeWhere((key, _) => _matches(parameters.filter, key));
    return _write(values);
  }

  @override
  Future<Map<String, Object>> getAll() => getAllWithParameters(GetAllParameters(filter: PreferencesFilter(prefix: _prefix)));

  @override
  Future<Map<String, Object>> getAllWithPrefix(String prefix) => getAllWithParameters(GetAllParameters(filter: PreferencesFilter(prefix: prefix)));

  @override
  Future<Map<String, Object>> getAllWithParameters(GetAllParameters parameters) async {
    final values = await _read();
    return {
      for (final MapEntry(:key, :value) in values.entries)
        if (_matches(parameters.filter, key)) key: value,
    };
  }

  @override
  Future<bool> remove(String key) async {
    final values = await _read();
    values.remove(key);
    return _write(values);
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    final values = await _read();
    values[key] = value;
    return _write(values);
  }
}
