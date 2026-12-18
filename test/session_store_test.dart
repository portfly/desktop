import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly/app/app_services.dart';
import 'package:portfly/core/platform/window_mode.dart';
import 'package:portfly/core/storage/session_store.dart';
import 'package:portfly/features/auth/application/auth_controller.dart';
import 'package:portfly_vault/portfly_vault.dart';

import 'support/memory_store.dart';
import 'support/shell_harness.dart';

class FailingVault implements Vault {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String? value) async => throw const VaultException('locked');
}

void main() {
  final account = {'id': 1, 'username': 'alice'};

  group('SessionStore.open', () {
    test('moves the old plain session into the vault and deletes it', () async {
      final legacy = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': account};
      final vault = MemoryVault();
      final store = await SessionStore.open(vault, legacy);
      expect(store.current!.access, 'a');
      expect(SessionRecord.decode(vault.value)!.refresh, 'r');
      expect(legacy.json.containsKey('portfly.session'), isFalse);
    });

    test('keeps the old session when the vault cannot be written', () async {
      final legacy = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': account};
      final store = await SessionStore.open(FailingVault(), legacy);
      expect(store.current!.access, 'a');
      expect(legacy.json.containsKey('portfly.session'), isTrue);
    });

    test('the vault wins over a leftover old session', () async {
      final legacy = MemoryStore()..json['portfly.session'] = {'access': 'old', 'account': account};
      final vault = MemoryVault(SessionRecord(access: 'new', refresh: 'r', account: account).encode());
      final store = await SessionStore.open(vault, legacy);
      expect(store.current!.access, 'new');
      expect(legacy.json.containsKey('portfly.session'), isFalse);
    });
  });

  group('device binding', () {
    late List<http.Request> requests;
    late http.Response Function(http.Request) handler;

    AppServices create(SessionStore session) {
      requests = [];
      final client = MockClient((r) async {
        requests.add(r);
        return handler(r);
      });
      final services = AppServices.create(
        storage: MemoryStore(),
        session: session,
        baseUrl: 'http://x',
        window: NoopWindowMode(),
        deviceLanguage: 'en',
        httpClient: client,
      );
      addTearDown(services.dispose);
      return services;
    }

    setUp(() => handler = (r) => r.url.path == '/auth/me/' ? jsonReply(accountJson()) : http.Response('', 204));

    test('a restored session without a key is bound once', () async {
      final vault = MemoryVault(SessionRecord(access: 'a', refresh: 'r', account: account).encode());
      final session = SessionStore(vault, SessionRecord.decode(vault.value));
      final services = create(session)..auth.restore();
      await pumpEventQueue();
      final bind = requests.firstWhere((r) => r.url.path == '/auth/device/');
      final saved = SessionRecord.decode(vault.value)!;
      expect(jsonDecode(bind.body), {'key': saved.device!.publicKey});
      expect(bind.headers[proofHeader], isNotNull);
      expect(saved.bound, isTrue);
      expect(services.auth.isSignedIn, isTrue);
      final me = requests.lastWhere((r) => r.url.path == '/auth/me/');
      expect(me.headers[proofHeader], saved.device!.proof('a', DateTime.fromMillisecondsSinceEpoch(int.parse(me.headers[proofHeader]!.split('.').first) * 1000)));

      requests.clear();
      final again = create(SessionStore(vault, SessionRecord.decode(vault.value)))..auth.restore();
      await pumpEventQueue();
      expect(requests.where((r) => r.url.path == '/auth/device/'), isEmpty);
      expect(again.auth.isSignedIn, isTrue);
    });

    test('a session bound to another device signs out', () async {
      handler = (r) => r.url.path == '/auth/device/'
          ? jsonReply({'code': 'device_bound', 'detail': 'x'}, 409)
          : jsonReply(accountJson());
      final vault = MemoryVault(SessionRecord(access: 'a', refresh: 'r', account: account).encode());
      final services = create(SessionStore(vault, SessionRecord.decode(vault.value)))..auth.restore();
      await pumpEventQueue();
      expect(services.auth.status, AuthStatus.signedOut);
      expect(vault.value, isNull);
    });

    test('a network error keeps the session and retries later', () async {
      handler = (r) => r.url.path == '/auth/device/' ? throw const SocketExceptionStub() : jsonReply(accountJson());
      final vault = MemoryVault(SessionRecord(access: 'a', refresh: 'r', account: account).encode());
      final services = create(SessionStore(vault, SessionRecord.decode(vault.value)))..auth.restore();
      await pumpEventQueue();
      expect(services.auth.isSignedIn, isTrue);
      final saved = SessionRecord.decode(vault.value)!;
      expect(saved.device, isNotNull);
      expect(saved.bound, isFalse);
    });

    test('signing in binds a new key before anything else', () async {
      handler = (r) => switch (r.url.path) {
        '/auth/login/password/' => jsonReply({'step': 'done', 'access': 'a2', 'refresh': 'r2'}),
        '/auth/me/' => jsonReply(accountJson()),
        _ => http.Response('', 204),
      };
      final vault = MemoryVault();
      final services = create(SessionStore(vault))..auth.restore();
      await services.auth.password('flow', 'secret');
      expect(requests.map((r) => r.url.path).take(3), ['/auth/login/password/', '/auth/device/', '/auth/me/']);
      final saved = SessionRecord.decode(vault.value)!;
      expect(saved.bound, isTrue);
      expect(saved.access, 'a2');
      await services.auth.logout();
      expect(vault.value, isNull);
    });
  });
}

class SocketExceptionStub implements Exception {
  const SocketExceptionStub();
}
