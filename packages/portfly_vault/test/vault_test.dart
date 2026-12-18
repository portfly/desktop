import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed;
import 'package:portfly_vault/portfly_vault.dart';
import 'package:test/test.dart';

void main() {
  group('DeviceKey', () {
    test('seed round trip keeps the same public key', () {
      final key = DeviceKey.generate();
      final again = DeviceKey.fromSeed(key.seed)!;
      expect(again.publicKey, key.publicKey);
      expect(key.publicKey.length, 43);
      expect(key.publicKey.contains('='), isFalse);
    });

    test('proof signs the timestamp and token hash', () {
      final key = DeviceKey.generate();
      final now = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      final proof = key.proof('token-1', now);
      final [stamp, signature] = proof.split('.');
      expect(stamp, '1700000000');
      final digest = sha256.convert(utf8.encode('token-1')).toString();
      final message = Uint8List.fromList(utf8.encode('portfly-proof:1700000000:$digest'));
      final public = ed.PublicKey(base64Url.decode(base64Url.normalize(key.publicKey)));
      expect(ed.verify(public, message, base64Url.decode(base64Url.normalize(signature))), isTrue);
      final other = Uint8List.fromList(utf8.encode('portfly-proof:1700000000:${sha256.convert(utf8.encode('token-2'))}'));
      expect(ed.verify(public, other, base64Url.decode(base64Url.normalize(signature))), isFalse);
    });

    test('bad seed', () {
      expect(DeviceKey.fromSeed(null), isNull);
      expect(DeviceKey.fromSeed('short'), isNull);
      expect(DeviceKey.fromSeed('!!!'), isNull);
    });
  });

  group('ServerClock', () {
    test('small difference is ignored', () {
      final clock = ServerClock();
      expect(clock.observe(HttpDate.format(DateTime.now().add(const Duration(seconds: 5)))), isFalse);
      expect(clock.now().difference(DateTime.now()).inSeconds.abs(), lessThan(2));
    });

    test('large difference is used', () {
      final clock = ServerClock();
      expect(clock.observe(HttpDate.format(DateTime.now().add(const Duration(hours: 2)))), isTrue);
      expect(clock.now().difference(DateTime.now()).inMinutes, inInclusiveRange(119, 120));
      expect(clock.observe(HttpDate.format(DateTime.now().add(const Duration(hours: 2)))), isFalse);
      expect(clock.observe('not a date'), isFalse);
    });
  });

  group('SessionRecord', () {
    test('round trip', () {
      final key = DeviceKey.generate();
      final record = SessionRecord(access: 'a', refresh: 'r', account: {'id': 1}, device: key, bound: true);
      final back = SessionRecord.decode(record.encode())!;
      expect(back.access, 'a');
      expect(back.refresh, 'r');
      expect(back.account, {'id': 1});
      expect(back.device!.publicKey, key.publicKey);
      expect(back.bound, isTrue);
    });

    test('old format without a device key', () {
      final back = SessionRecord.decode(
        jsonEncode({
          'access': 'a',
          'refresh': 'r',
          'account': {'id': 1},
        }),
      )!;
      expect(back.device, isNull);
      expect(back.bound, isFalse);
    });

    test('garbage', () {
      expect(SessionRecord.decode(null), isNull);
      expect(SessionRecord.decode('{'), isNull);
      expect(SessionRecord.decode('[]'), isNull);
      expect(SessionRecord.decode('{"access":"a"}'), isNull);
    });
  });

  group('PrivateFileVault', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('vault'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('write, read, delete; only the owner can read', () async {
      final vault = PrivateFileVault(File('${dir.path}/a/session.json'));
      expect(await vault.read(), isNull);
      await vault.write('secret');
      expect(await vault.read(), 'secret');
      if (!Platform.isWindows) {
        final mode = (await File('${dir.path}/a/session.json').stat()).mode & 0x1ff;
        expect(mode, 0x180);
      }
      await vault.write(null);
      expect(await vault.read(), isNull);
    });
  });

  group('SecretServiceVault', () {
    test('falls back to the file when there is no session bus', () async {
      final dir = Directory.systemTemp.createTempSync('vault');
      addTearDown(() => dir.deleteSync(recursive: true));
      final fallback = PrivateFileVault(File('${dir.path}/session.json'));
      final result = await Process.run(
        Platform.resolvedExecutable,
        ['run', 'test/support/no_bus.dart', dir.path],
        environment: {'DBUS_SESSION_BUS_ADDRESS': 'unix:path=${dir.path}/missing'},
      );
      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(await fallback.read(), 'via-file');
    }, testOn: 'linux');

    test(
      'real keyring round trip',
      () async {
        final vault = SecretServiceVault(
          fallback: MemoryVault(),
          attributes: const {'application': 'me.portfly.app.test', 'key': 'vault-test'},
        );
        await vault.write('first');
        expect(await vault.read(), 'first');
        await vault.write('second');
        expect(await vault.read(), 'second');
        await vault.write(null);
        expect(await vault.read(), isNull);
      },
      testOn: 'linux',
      skip: Platform.environment['PORTFLY_KEYRING_TEST'] == '1' ? false : 'set PORTFLY_KEYRING_TEST=1 with an unlocked keyring',
    );
  });
}
