import 'dart:io';

import 'package:path/path.dart' as path;

import 'dpapi.dart';
import 'keychain.dart';
import 'secret_service.dart';

/// Sessiya (tokenlar, akkaunt, qurilma kaliti) — bitta maxfiy matn. Ilova ham, `portfly` buyrug'i ham shu yerdan o'qiydi.
abstract interface class Vault {
  Future<String?> read();

  Future<void> write(String? value);
}

class VaultException implements Exception {
  const VaultException(this.message);

  final String message;

  @override
  String toString() => 'VaultException: $message';
}

const vaultService = 'me.portfly.app';
const vaultAccount = 'session';

/// OS ombori: Windows — DPAPI bilan shifrlangan fayl (%APPDATA%\Portfly\session.dat), macOS — Keychain,
/// Linux — Secret Service (GNOME Keyring, KWallet). Linux'da Secret Service bo'lmasa — faqat egasi o'qiy oladigan fayl.
Vault openVault([Map<String, String>? environment]) {
  final env = environment ?? Platform.environment;
  if (Platform.isWindows) return DpapiVault(File(path.join(env['APPDATA'] ?? '', 'Portfly', 'session.dat')));
  if (Platform.isMacOS) return KeychainVault();
  final data = env['XDG_DATA_HOME'];
  final base = data == null || data.isEmpty ? path.join(env['HOME'] ?? '', '.local', 'share') : data;
  return SecretServiceVault(fallback: PrivateFileVault(File(path.join(base, 'me.portfly.app', 'session.json'))));
}

/// Faqat egasi o'qiy oladigan fayl (0600). Shifrlanmagan — OS ombori bo'lmagan Linux uchun zaxira yo'l.
class PrivateFileVault implements Vault {
  PrivateFileVault(this.file);

  final File file;

  @override
  Future<String?> read() async {
    try {
      return await file.readAsString();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> write(String? value) async {
    if (value == null) {
      if (await file.exists()) await file.delete();
      return;
    }
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString('');
    if (!Platform.isWindows) await Process.run('chmod', ['600', temp.path]);
    await temp.writeAsString(value, flush: true);
    await temp.rename(file.path);
  }
}

class MemoryVault implements Vault {
  MemoryVault([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String? value) async => this.value = value;
}
