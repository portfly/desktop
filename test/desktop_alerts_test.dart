import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/core/platform/system_notifier.dart';
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/features/notifications/application/desktop_alerts.dart';
import 'package:portfly_app/features/tasks/data/task_models.dart';

import 'support/memory_store.dart';
import 'support/shell_harness.dart' show accountJson, jsonReply, pageOf;

typedef Shown = ({int id, String title, String body, String payload, NoteFace? face});

class FakeNotifier implements SystemNotifier {
  final shown = <Shown>[];
  final cancelled = <int>[];
  NotificationTap? tap;

  @override
  Future<void> start(NotificationTap onTap) async => tap = onTap;

  @override
  Future<void> show({required int id, required String title, required String body, required String payload, NoteFace? face}) async =>
      shown.add((id: id, title: title, body: body, payload: payload, face: face));

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> dispose() async {}
}

Map<String, Object?> person(int id, String name) => {'id': id, 'username': 'u$id', 'full_name': name, 'photo': null};

Map<String, Object?> messageJson({int author = 2, String content = 'Hello', String kind = 'message', List<Object?> users = const []}) => {
  'id': 9,
  'port': 5,
  'kind': kind,
  'content': content,
  'created_at': '2030-01-01T10:00:00Z',
  'updated_at': '2030-01-01T10:00:00Z',
  'user': person(author, 'Sara Yusupova'),
  'mentions': {'users': users, 'tasks': <Object?>[], 'documents': <Object?>[]},
};

class Setup {
  Setup({Map<String, Object?>? message, this.focused = false, this.noteUrl = '/ports/abc/tasks'}) {
    final client = MockClient.streaming((request, _) async {
      requests.add('${request.method} ${request.url.path}');
      http.StreamedResponse send(http.Response r) => http.StreamedResponse(Stream.value(r.bodyBytes), r.statusCode, headers: r.headers);
      return switch (request.url.path) {
        '/events/' => http.StreamedResponse(events.stream, 200, headers: {'content-type': 'text/event-stream'}),
        '/ports/messages/9/' => send(jsonReply(message ?? messageJson())),
        '/ports/' => send(
          jsonReply(
            pageOf([
              {'id': 5, 'uid': 'abc', 'name': 'Coffee shop', 'desc': '', 'status': 'active', 'role': 'owner', 'is_admin': false, 'team': <Object?>[]},
            ]),
          ),
        ),
        '/notifications/' => send(
          jsonReply(
            pageOf([
              {'id': 70, 'kind': 'task', 'title': 'New task', 'body': 'Logo', 'url': noteUrl, 'is_read': false, 'created_at': '2030-01-01T10:00:00Z'},
            ]),
          ),
        ),
        '/auth/me/' => send(jsonReply(accountJson())),
        _ => send(jsonReply({'unread': 0})),
      };
    });
    final store = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': accountJson()};
    services = AppServices.create(storage: store, baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client)..auth.restore();
    alerts = DesktopAlerts(services: services, notifier: notifier, focused: () => focused, onOpen: (route, token) => opened.add((route, token)));
  }

  final bool focused;
  final String noteUrl;
  final events = StreamController<List<int>>();
  final requests = <String>[];
  final notifier = FakeNotifier();
  final opened = <(String?, String?)>[];
  late final AppServices services;
  late final DesktopAlerts alerts;

  Future<void> start() async {
    await alerts.start();
    services.live.start();
    await send({'type': 'ready'});
  }

  Future<void> send(Map<String, Object?> event) async {
    events.add(utf8.encode('data: ${jsonEncode(event)}\n\n'));
    await pumpEventQueue();
  }

  Future<void> sendMessage() => send({'type': 'message', 'port': 5, 'id': 9, 'action': 'created'});
}

PortRef _chat(int id, String uid) => PortRef.fromJson({'id': id, 'uid': uid, 'name': uid, 'team': <Object?>[]});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a chat message pops up and opens its chat', () async {
    final s = Setup();
    await s.start();
    await s.sendMessage();

    final note = s.notifier.shown.single;
    expect((note.title, note.body), ('Sara Yusupova · Coffee shop', 'Hello'));
    expect(note.face, (name: 'Sara Yusupova', photo: null));

    s.notifier.tap!(note.payload, 'token');
    expect(s.opened.single, ('/messages?port=abc', 'token'));

    await s.send({'type': 'read', 'port': 5});
    expect(s.notifier.cancelled, [note.id]);
  });

  test('a photo without text says so', () async {
    final s = Setup(message: messageJson(content: ''));
    await s.start();
    await s.sendMessage();
    expect(s.notifier.shown.single.body, 'Photo');
  });

  test('long text is shortened', () async {
    final s = Setup(message: messageJson(content: 'a' * 500));
    await s.start();
    await s.sendMessage();
    expect(s.notifier.shown.single.body.length, 201);
  });

  for (final (name, message) in [
    ('own messages', messageJson(author: 1)),
    ('activity entries', messageJson(kind: 'event')),
    ('messages that mention me, the notification covers them', messageJson(users: [person(1, 'Ali')])),
  ]) {
    test('skips $name', () async {
      final s = Setup(message: message);
      await s.start();
      await s.sendMessage();
      expect(s.notifier.shown, isEmpty);
    });
  }

  test('a notification pops up, opens its page and is marked as read', () async {
    final s = Setup();
    await s.start();
    await s.send({'type': 'notification', 'id': 70});

    final note = s.notifier.shown.single;
    expect((note.title, note.body), ('New task', 'Logo'));

    s.notifier.tap!(note.payload, null);
    await pumpEventQueue();
    expect(s.opened.single, ('/ports/abc?tab=tasks', null));
    expect(s.requests, contains('POST /notifications/70/read/'));
  });

  test('pops up while the window is in front, except for the chat that is open', () async {
    final other = Setup(focused: true)..services.openChat = _chat(6, 'other');
    await other.start();
    await other.sendMessage();
    await other.send({'type': 'notification', 'id': 70});
    expect(other.notifier.shown, hasLength(2));

    final open = Setup(focused: true, noteUrl: '/messages?port=abc')..services.openChat = _chat(5, 'abc');
    await open.start();
    await open.sendMessage();
    await open.send({'type': 'notification', 'id': 70});
    expect(open.notifier.shown, isEmpty);

    final behind = Setup(noteUrl: '/messages?port=abc')..services.openChat = _chat(5, 'abc');
    await behind.start();
    await behind.sendMessage();
    await behind.send({'type': 'notification', 'id': 70});
    expect(behind.notifier.shown, hasLength(2));
  });

  test('stays quiet when switched off', () async {
    final off = Setup();
    off.services.settings.systemNotifications = false;
    await off.start();
    await off.sendMessage();
    await off.send({'type': 'notification', 'id': 70});
    expect(off.notifier.shown, isEmpty);
  });
}
