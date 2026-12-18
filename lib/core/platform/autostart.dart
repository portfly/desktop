import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;

import '../storage/key_value_store.dart';

/// Kompyuter yonganda ochilish: oyna ko'rsatilmaydi, faqat soat yonidagi belgi chiqadi.
const kHiddenArgument = '--hidden';

const _desktopFile = 'me.portfly.app.desktop';
const _registryKey = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
const _registryName = 'Portfly';
const _channel = MethodChannel('portfly/autostart');
const _setUpKey = 'portfly.autostart.setUp';

/// Ilovani kompyuter bilan birga ishga tushirish. Holat tizimning o'zidan o'qiladi.
class Autostart {
  const Autostart();

  /// null — bu tizim versiyasida imkoni yo'q.
  Future<bool?> isEnabled() async {
    try {
      return switch (defaultTargetPlatform) {
        TargetPlatform.linux => _entry.existsSync(),
        TargetPlatform.windows => (await Process.run('reg', ['query', _registryKey, '/v', _registryName])).exitCode == 0,
        TargetPlatform.macOS => await _channel.invokeMethod<bool>('isEnabled'),
        _ => null,
      };
    } catch (e) {
      debugPrint('Autostart: $e');
      return null;
    }
  }

  Future<void> setEnabled(bool value) async {
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.linux:
          value ? await _writeEntry() : await _entry.delete();
        case TargetPlatform.windows:
          await Process.run(
            'reg',
            value
                ? ['add', _registryKey, '/v', _registryName, '/t', 'REG_SZ', '/d', '"${Platform.resolvedExecutable}" $kHiddenArgument', '/f']
                : ['delete', _registryKey, '/v', _registryName, '/f'],
          );
        case TargetPlatform.macOS:
          await _channel.invokeMethod<bool>('setEnabled', value);
        default:
          return;
      }
    } catch (e) {
      debugPrint('Autostart: $e');
    }
  }

  /// Birinchi ochilishda kompyuter bilan birga ishga tushish yoqiladi; keyin foydalanuvchi tanlovi o'zgartirilmaydi.
  Future<void> setUp(KeyValueStore storage) async {
    if (!kReleaseMode) return;
    if (storage.readString(_setUpKey) != null) return refresh();
    final enabled = await isEnabled();
    if (enabled == null) return;
    if (!enabled) await setEnabled(true);
    await storage.writeString(_setUpKey, '1');
  }

  /// Yoqilgan yozuvni joriy dastur yo'li bilan qayta yozadi: dastur nomi yoki joyi o'zgarsa ham kompyuter yonganda ochilaveradi.
  Future<void> refresh() async {
    if (!kReleaseMode || defaultTargetPlatform == TargetPlatform.macOS) return;
    if (await isEnabled() == true) await setEnabled(true);
  }

  File get _entry {
    final env = Platform.environment;
    final config = env['XDG_CONFIG_HOME'];
    return File(path.join(config == null || config.isEmpty ? path.join(env['HOME'] ?? '', '.config') : config, 'autostart', _desktopFile));
  }

  Future<void> _writeEntry() async {
    await _entry.parent.create(recursive: true);
    await _entry.writeAsString(autostartEntry(Platform.environment['APPIMAGE'] ?? Platform.resolvedExecutable));
  }
}

String autostartEntry(String executable) {
  final quoted = executable.replaceAllMapped(RegExp(r'["`$\\]'), (m) => '\\${m[0]}').replaceAll(r'\', r'\\').replaceAll('%', '%%');
  return '[Desktop Entry]\nType=Application\nName=Portfly\nIcon=me.portfly.app\nExec="$quoted" $kHiddenArgument\nX-GNOME-Autostart-enabled=true\n';
}
