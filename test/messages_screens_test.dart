import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/app/app_settings.dart';
import 'package:portfly_app/app/shell/app_scaffold.dart';
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/core/theme/app_theme.dart';
import 'package:portfly_app/core/widgets/app_modal.dart';
import 'package:portfly_app/features/messages/presentation/chat_image.dart';
import 'package:portfly_app/features/messages/presentation/messages_screen.dart';
import 'package:portfly_app/l10n/l10n.dart';

import 'support/fake_images.dart';
import 'support/memory_store.dart';

Map<String, Object?> user(int id, String username, String name) => {'id': id, 'username': username, 'full_name': name, 'photo': null, 'badges': <String>[]};

final me = user(1, 'owner_one', 'Owner One');
final bob = user(2, 'member_two', 'Member Two');

Map<String, Object?> port({int id = 7, String uid = 'abcdefghijk', String name = 'Mobile redesign', String status = 'track', String role = 'owner'}) => {
  'id': id,
  'uid': uid,
  'name': name,
  'desc': 'Redesign the app',
  'owner': me,
  'role': role,
  'is_admin': false,
  'status': status,
  'deadline': null,
  'team': [
    {'user': me, 'title': 'Owner', 'role': 'owner'},
    {'user': bob, 'title': 'Designer', 'role': 'member'},
  ],
};

Map<String, Object?> message(
  int id,
  String content, {
  int portId = 7,
  Map<String, Object?>? from,
  String kind = 'message',
  String? at,
  Map<String, Object?>? mentions,
  Map<String, Object?>? reply,
  bool replyDeleted = false,
}) => {
  'id': id,
  'port': portId,
  'port_uid': 'abcdefghijk',
  'reply': reply,
  'reply_deleted': replyDeleted,
  'user': from ?? bob,
  'kind': kind,
  'content': content,
  'image_url': null,
  'image_width': null,
  'image_height': null,
  'mentions': mentions ?? {'users': <Object>[], 'tasks': <Object>[], 'documents': <Object>[]},
  'created_at': at ?? '2026-11-04T10:00:00Z',
  'updated_at': at ?? '2026-11-04T10:00:00Z',
  'delete_until': DateTime.now().toUtc().add(const Duration(minutes: 10)).toIso8601String(),
};

Map<String, Object?> page(List<Object?> results) => {'count': results.length, 'next': null, 'previous': null, 'results': results};

class Harness {
  Harness(this.handler);

  final Object? Function(http.Request request) handler;
  final List<http.Request> requests = [];
  final visible = ValueNotifier(true);
  AppServices? services;

  Future<void> pump(WidgetTester tester, {String? portUid, Size size = const Size(1200, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': me};
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path == '/auth/me/') return http.Response(jsonEncode(me), 200, headers: {'content-type': 'application/json'});
      final body = handler(request);
      return body is http.Response ? body : http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json'});
    });
    final services = this.services = AppServices.create(storage: store, baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client)
      ..auth.restore();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => ValueListenableBuilder(
            valueListenable: visible,
            builder: (_, enabled, child) => TickerMode(enabled: enabled, child: child!),
            child: MessagesScreen(portUid: portUid),
          ),
        ),
        GoRoute(
          path: '/u/:username',
          builder: (_, s) => Scaffold(body: Text('profile ${s.pathParameters['username']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      AppServicesScope(
        services: services,
        child: AppSettingsScope(
          settings: services.settings,
          child: MaterialApp.router(
            theme: AppTheme.light(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Iterable<http.Request> where(String method, String path) => requests.where((r) => r.method == method && r.url.path == path);
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

Object? chatApi(http.Request r, {List<Object?>? messages, List<Object?>? ports}) {
  final path = r.url.path;
  if (path == '/ports/') return page(ports ?? [port(), port(id: 8, uid: 'bbbbbbbbbbb', name: 'Landing page')]);
  if (path == '/ports/messages/unread/') {
    return {
      'unread': 2,
      'ports': {'8': 2},
    };
  }
  if (path == '/ports/messages/read/') return {'unread': 0, 'ports': <String, Object?>{}};
  if (path == '/ports/messages/' && r.method == 'GET') {
    final wanted = r.url.queryParameters['port'];
    final all =
        messages ??
        [
          message(3, 'started #ABC', kind: 'event', from: me),
          message(2, 'Hello @owner_one', at: '2026-11-04T09:00:00Z'),
          message(1, 'First note', from: me, at: '2026-11-03T09:00:00Z'),
        ];
    return page(wanted == null ? [all.first] : all);
  }
  if (path == '/ports/tasks/') {
    return page([
      {'id': 5, 'key': 'ABC', 'title': 'Design login', 'type': 'task', 'group': 'todo', 'port': 7},
    ]);
  }
  if (path == '/ports/documents/') return page([]);
  return page([]);
}

void main() {
  testWidgets('MessagesScreen shows the inbox and the first conversation side by side', (tester) async {
    final harness = Harness(
      (r) => chatApi(
        r,
        messages: [
          message(3, 'started #ABC', kind: 'event', from: me),
          message(2, 'Hello @owner_one'),
          message(1, 'First note', from: me, at: '2026-11-03T09:00:00Z'),
        ],
      ),
    );
    await harness.pump(tester);

    expect(find.byType(AppTopBar), findsNothing);
    expect(find.text('Landing page'), findsOneWidget);
    expect(find.text('Mobile redesign'), findsWidgets);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Hello @owner_one', findRichText: true), findsOneWidget);
    expect(find.text('First note', findRichText: true), findsOneWidget);
    expect(find.text('Member Two'), findsWidgets);
    expect(find.textContaining('started #ABC', findRichText: true), findsWidgets);
    expect(find.text('Write a message…'), findsOneWidget);
    expect(harness.where('POST', '/ports/messages/read/'), isNotEmpty);
    expect(harness.where('GET', '/ports/messages/').any((r) => r.url.queryParameters['port'] == '7'), isTrue);
    await unmount(tester);
  });

  testWidgets('a chat behind another tab leaves new messages unread until it is back', (tester) async {
    var messages = [message(1, 'First note', from: me)];
    final harness = Harness((r) => chatApi(r, messages: messages));
    await harness.pump(tester);
    final read = harness.where('POST', '/ports/messages/read/').length;

    harness.visible.value = false;
    await tester.pump();
    messages = [message(2, 'While you were away'), ...messages];
    await tester.pump(const Duration(seconds: 13));
    await tester.pump();
    expect(harness.where('POST', '/ports/messages/read/').length, read);
    expect(harness.services!.openChat, isNull);

    harness.visible.value = true;
    await tester.pumpAndSettle();
    expect(harness.where('POST', '/ports/messages/read/').length, read + 1);
    expect(find.text('While you were away', findRichText: true), findsWidgets);
    expect(harness.services!.openChat?.id, 7);
    await unmount(tester);
    expect(harness.services!.openChat, isNull);
  });

  testWidgets('tapping a chat image opens the fullscreen viewer and Close or Esc pops it', (tester) async {
    useFakeImages();
    final harness = Harness(
      (r) => chatApi(
        r,
        messages: [
          {...message(2, 'Look at this'), 'image_url': '/ports/messages/2/image/', 'image_width': 400, 'image_height': 300},
        ],
      ),
    );
    await harness.pump(tester);

    Future<void> open() async {
      await tester.tap(find.byType(ChatImage));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await open();
    expect(tester.getSize(find.byType(InteractiveViewer)), const Size(1200, 900));
    expect(find.text('Write a message…'), findsNothing);

    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.text('Write a message…'), findsOneWidget);

    await open();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsNothing);
    await unmount(tester);
  });

  group('clipboard and message actions', () {
    late List<MethodCall> platform;

    void mockClipboard(WidgetTester tester, {List<String> files = const [], Uint8List? image, String? text}) {
      platform = [];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(const MethodChannel('pasteboard'), (call) async {
        if (call.method == 'files') return files;
        if (call.method == 'image') return image;
        return null;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        platform.add(call);
        if (call.method == 'Clipboard.getData') return text == null ? null : {'text': text};
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(const MethodChannel('pasteboard'), null);
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
    }

    Future<void> realWait(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    Future<void> ctrlV(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await realWait(tester);
    }

    TextEditingController composer(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField).last).controller!;

    Finder inModal(String text) => find.descendant(of: find.byType(AppModal), matching: find.text(text));

    final variant = TargetPlatformVariant.only(TargetPlatform.linux);

    testWidgets('Copy text writes the message to the clipboard', (tester) async {
      mockClipboard(tester);
      final harness = Harness((r) => chatApi(r, messages: [message(2, 'Hello there')]));
      await harness.pump(tester);

      await tester.longPress(find.text('Hello there', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(inModal('Copy text'));
      await tester.pumpAndSettle();

      final set = platform.singleWhere((c) => c.method == 'Clipboard.setData');
      expect((set.arguments as Map)['text'], 'Hello there');
      expect(find.text('Copied'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a closed port offers only copy items', (tester) async {
      mockClipboard(tester);
      final harness = Harness(
        (r) => chatApi(
          r,
          ports: [port(status: 'done')],
          messages: [message(2, 'Old news', from: me)],
        ),
      );
      await harness.pump(tester);

      await tester.longPress(find.text('Old news', findRichText: true));
      await tester.pumpAndSettle();

      expect(inModal('Copy text'), findsOneWidget);
      expect(inModal('Edit'), findsNothing);
      expect(inModal('Delete'), findsNothing);
      await unmount(tester);
    });

    testWidgets('Ctrl+V with text replaces the selection once', (tester) async {
      mockClipboard(tester, text: 'there');
      final harness = Harness((r) => chatApi(r));
      await harness.pump(tester);

      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      final controller = composer(tester);
      controller.value = const TextEditingValue(text: 'hello world', selection: TextSelection(baseOffset: 6, extentOffset: 11));
      await tester.pump();

      await ctrlV(tester);

      expect(controller.text, 'hello there');
      expect(controller.selection, const TextSelection.collapsed(offset: 11));
      await unmount(tester);
    }, variant: variant);

    testWidgets('Ctrl+V with an image sets the attachment', (tester) async {
      mockClipboard(tester, image: onePixelPng);
      final harness = Harness((r) => chatApi(r));
      await harness.pump(tester);

      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      await ctrlV(tester);

      expect(find.text('pasted.png'), findsOneWidget);
      expect(find.byType(Image), findsWidgets);
      expect(composer(tester).text, isEmpty);
      await unmount(tester);
    }, variant: variant);

    testWidgets('Ctrl+V with a PDF uploads it and inserts its key', (tester) async {
      final dir = (await tester.runAsync(() => Directory.systemTemp.createTemp('portfly_test_')))!;
      addTearDown(() => dir.deleteSync(recursive: true));
      final pdf = File('${dir.path}/spec.pdf')..writeAsBytesSync([1, 2, 3]);
      mockClipboard(tester, files: [pdf.path]);
      final harness = Harness((r) {
        if (r.url.path == '/ports/documents/' && r.method == 'POST') {
          return {'id': 1, 'key': 'MFR', 'name': 'spec.pdf', 'kind': 'pdf', 'size': 3, 'extension': 'pdf', 'url': '/ports/documents/1/download/'};
        }
        return chatApi(r);
      });
      await harness.pump(tester);

      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      await ctrlV(tester);

      expect(harness.where('POST', '/ports/documents/'), hasLength(1));
      expect(composer(tester).text, '#MFR ');
      await unmount(tester);
    }, variant: variant);

    testWidgets('Ctrl+V with an empty clipboard does nothing', (tester) async {
      mockClipboard(tester);
      final harness = Harness((r) => chatApi(r));
      await harness.pump(tester);

      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      final controller = composer(tester);
      controller.value = const TextEditingValue(text: 'keep me', selection: TextSelection.collapsed(offset: 4));
      await tester.pump();
      await ctrlV(tester);

      expect(controller.value.text, 'keep me');
      expect(controller.selection, const TextSelection.collapsed(offset: 4));
      expect(harness.requests.where((r) => r.url.path == '/ports/documents/' && r.method == 'POST'), isEmpty);
      await unmount(tester);
    }, variant: variant);

    testWidgets('SelectionArea keeps right click and mention taps working', (tester) async {
      mockClipboard(tester);
      final mentions = {
        'users': <Object>[],
        'tasks': [
          {'id': 5, 'key': 'ABC', 'title': 'Fix login', 'group': 'todo'},
        ],
        'documents': <Object>[],
      };
      final harness = Harness((r) {
        if (r.url.path == '/ports/tasks/5/') {
          return {
            'id': 5,
            'port': 7,
            'port_uid': 'abcdefghijk',
            'key': 'ABC',
            'title': 'Fix login',
            'desc': 'About the login',
            'type': 'task',
            'group': 'todo',
            'priority': 'medium',
            'status': 'task',
            'level': 'normal',
            'order': 1,
            'assignees': <Object>[],
            'time_spent': 0,
            'timer_started_at': null,
          };
        }
        if (r.url.path == '/ports/tasks/5/timers/') return <Object>[];
        return chatApi(r, messages: [message(2, 'Look at #ABC now', mentions: mentions)]);
      });
      await harness.pump(tester);

      expect(find.byType(SelectionArea), findsOneWidget);
      final bubble = tester.getCenter(find.text('Look at #ABC Fix login now', findRichText: true));
      await tester.tapAt(bubble, buttons: kSecondaryButton, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(inModal('Copy text'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(AppModal), findsNothing);

      final range = find.textRange.ofSubstring('#ABC Fix login').evaluate().single;
      final paragraph = range.renderObject;
      final box = paragraph.getBoxesForSelection(TextSelection(baseOffset: range.textRange.start, extentOffset: range.textRange.end)).first.toRect();
      await tester.tapAt(paragraph.localToGlobal(box.center), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('About the login'), findsOneWidget);
      await unmount(tester);
    }, variant: variant);
  });

  testWidgets('MessagesScreen sends a message to the open conversation', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/messages/' && r.method == 'POST') return message(10, 'On my way', from: me, at: '2026-11-04T11:00:00Z');
      return chatApi(r);
    });
    await harness.pump(tester);

    await tester.enterText(find.byType(TextField).last, 'On my way');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    final post = harness.where('POST', '/ports/messages/').single;
    expect(jsonDecode(post.body), {'port': 7, 'content': 'On my way'});
    expect(find.text('On my way', findRichText: true), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('typing @ suggests team members and inserts the username', (tester) async {
    final harness = Harness(chatApi);
    await harness.pump(tester);

    final field = find.byType(TextField).last;
    await tester.enterText(field, 'hi @mem');
    await tester.pumpAndSettle();
    expect(find.text('Member Two'), findsWidgets);
    await tester.tap(find.text('@member_two'));
    await tester.pumpAndSettle();
    expect((tester.widget(field) as TextField).controller!.text, 'hi @member_two ');
    await unmount(tester);
  });

  testWidgets('own messages can be edited from the long-press menu', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/messages/1/' && r.method == 'PATCH') return message(1, 'First note, fixed', from: me, at: '2026-11-03T09:00:00Z');
      return chatApi(r);
    });
    await harness.pump(tester);

    await tester.longPress(find.text('First note', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Editing message'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'First note, fixed');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    final patch = harness.where('PATCH', '/ports/messages/1/').single;
    expect(jsonDecode(patch.body), {'content': 'First note, fixed'});
    expect(find.text('First note, fixed', findRichText: true), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('replying from the long-press menu sends reply_to and shows the quote', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/messages/' && r.method == 'POST') {
        return message(
          10,
          'Sure',
          from: me,
          at: '2026-11-04T11:00:00Z',
          reply: {'id': 2, 'user': bob, 'content': 'Hello @owner_one', 'has_image': false},
        );
      }
      return chatApi(r);
    });
    await harness.pump(tester);

    await tester.longPress(find.text('Hello @owner_one', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.text('Replying to Member Two'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Sure');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    final post = harness.where('POST', '/ports/messages/').single;
    expect(jsonDecode(post.body), {'port': 7, 'content': 'Sure', 'reply_to': 2});
    expect(find.text('Replying to Member Two'), findsNothing);
    expect(find.text('Sure', findRichText: true), findsOneWidget);
    expect(find.text('Member Two'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('Escape cancels a reply and a deleted original shows as deleted', (tester) async {
    final harness = Harness(
      (r) => chatApi(
        r,
        messages: [
          message(5, 'Answer', from: me, at: '2026-11-04T11:00:00Z', replyDeleted: true),
          message(2, 'Question', at: '2026-11-04T09:00:00Z'),
        ],
      ),
    );
    await harness.pump(tester);
    expect(find.text('Message deleted'), findsOneWidget);

    await tester.longPress(find.text('Question', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.text('Replying to Member Two'), findsOneWidget);
    await tester.tap(find.byType(TextField).last);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Replying to Member Two'), findsNothing);
    await unmount(tester);
  });

  testWidgets('on desktop pointing at a message shows Reply and Delete', (tester) async {
    final harness = Harness((r) {
      if (r.method == 'DELETE') return http.Response('', 204);
      return chatApi(r);
    });
    await harness.pump(tester);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    Offset note() => tester.getCenter(find.text('First note', findRichText: true).first);
    await mouse.moveTo(note());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Reply'));
    await tester.pumpAndSettle();
    expect(find.text('Replying to You'), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    await mouse.moveTo(note());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text('Delete')));
    await tester.pumpAndSettle();
    expect(harness.where('DELETE', '/ports/messages/1/'), hasLength(1));
    expect(find.text('Replying to You'), findsNothing);
    await unmount(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('other people messages offer no edit menu to a member', (tester) async {
    final harness = Harness((r) => chatApi(r, ports: [port(role: 'accepted')]));
    await harness.pump(tester);

    await tester.longPress(find.text('Hello @owner_one', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    await unmount(tester);
  });

  testWidgets('closed ports show history without a composer', (tester) async {
    final harness = Harness((r) => chatApi(r, ports: [port(status: 'done')]));
    await harness.pump(tester);

    expect(find.text('This port is closed. The chat history is read-only.'), findsOneWidget);
    expect(find.text('Write a message…'), findsNothing);
    expect(find.text('COMPLETED'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('on a phone the conversation is pushed and the port query opens it directly', (tester) async {
    final harness = Harness(chatApi);
    await harness.pump(tester, size: const Size(400, 800));

    expect(find.text('Write a message…'), findsNothing);
    await tester.tap(find.text('Mobile redesign'));
    await tester.pumpAndSettle();
    expect(find.text('Write a message…'), findsOneWidget);
    expect(find.text('First note', findRichText: true), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Write a message…'), findsNothing);
    await unmount(tester);

    final direct = Harness(chatApi);
    await direct.pump(tester, portUid: 'bbbbbbbbbbb', size: const Size(400, 800));
    expect(find.text('Write a message…'), findsOneWidget);
    expect(direct.where('GET', '/ports/messages/').any((r) => r.url.queryParameters['port'] == '8'), isTrue);
    await unmount(tester);
  });

  testWidgets('MessagesScreen explains an empty inbox', (tester) async {
    final harness = Harness((r) => r.url.path == '/ports/messages/unread/' ? {'unread': 0, 'ports': <String, Object?>{}} : page([]));
    await harness.pump(tester);

    expect(find.text('No conversations yet'), findsOneWidget);
    await unmount(tester);
  });
}
