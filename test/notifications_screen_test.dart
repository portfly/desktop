import 'dart:async';

import 'package:flutter/material.dart' hide Page;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly_app/app/shell/app_shell.dart';
import 'package:portfly_app/core/config/app_config.dart';
import 'package:portfly_app/core/network/json.dart';
import 'package:portfly_app/features/notifications/data/notification_models.dart';
import 'package:portfly_app/features/messages/presentation/messages_screen.dart';
import 'package:portfly_app/features/notifications/presentation/notifications_screen.dart';
import 'package:portfly_app/features/ports/presentation/port_screen.dart';
import 'package:portfly_app/features/tasks/presentation/tasks_screen.dart';

import 'support/ports_harness.dart' show portJson;
import 'support/shell_harness.dart';

Map<String, Object?> note(
  int id, {
  String title = 'Title',
  bool read = false,
  String url = '/ports/abc123/tasks',
  Object? actor,
  String created = '2030-01-02T10:00:00Z',
}) => {'id': id, 'kind': 'task_assigned', 'title': title, 'body': 'Body $id', 'url': url, 'actor': actor, 'is_read': read, 'created_at': created};

void main() {
  test('parses a notification and its page', () {
    final page = Page.fromJson({
      'results': [
        note(3, actor: {'id': 2, 'username': 'dilshod', 'full_name': 'Dilshod K', 'photo': null, 'badges': <String>[]}),
        note(2, read: true),
      ],
      'next': 'http://x/notifications/?page=2',
    }, AppNotification.fromJson);
    expect(page.hasMore, isTrue);
    expect(page.items.first.actor?.name, 'Dilshod K');
    expect(page.items.first.isRead, isFalse);
    expect(page.items.last.withRead(false).isRead, isFalse);
    expect(page.items.last.actor, isNull);
    expect(Page.fromJson({'results': <Object>[], 'next': null}, AppNotification.fromJson).hasMore, isFalse);
  });

  testWidgets('lists notifications, marks one read and opens its port', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') {
        return pageOf([note(5, title: 'New task for you'), note(4, title: 'Old news', read: true, created: '2020-01-01T10:00:00Z')]);
      }
      if (r.url.path == '/notifications/unread-count/') return {'unread': 1};
      if (r.method == 'POST') return {};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    expect(find.text('New task for you'), findsOneWidget);
    expect(find.text('Old news'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);

    await tester.tap(find.text('New task for you'));
    await tester.pumpAndSettle();

    expect(harness.where('POST', '/notifications/5/read/'), hasLength(1));
    expect(find.text('port abc123 tab=tasks'), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('marks everything read', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return pageOf([note(5), note(4)]);
      if (r.url.path == '/notifications/unread-count/') return {'unread': 2};
      if (r.method == 'POST') return jsonReply({});
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();

    expect(harness.where('POST', '/notifications/read-all/'), hasLength(1));
    await harness.dispose(tester);
  });

  testWidgets('loads older notifications before the last id and switches to unread', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') {
        if (r.url.queryParameters['before'] == '4') return pageOf([note(3, title: 'Third')]);
        if (r.url.queryParameters['unread'] == 'true') return pageOf([note(5, title: 'Only unread')]);
        return pageOf([note(5, title: 'First'), note(4, title: 'Second')], more: true);
      }
      if (r.url.path == '/notifications/unread-count/') return {'unread': 1};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    await tester.ensureVisible(find.text('Show older'));
    await tester.tap(find.text('Show older'));
    await tester.pumpAndSettle();
    expect(find.text('Third'), findsOneWidget);
    expect(find.text('Show older'), findsNothing);
    expect(harness.where('GET', '/notifications/').map((r) => r.url.queryParameters['before']), contains('4'));

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Only unread'), findsOneWidget);
    expect(find.text('First'), findsNothing);
    await harness.dispose(tester);
  });

  testWidgets('polling brings new notifications to the top', (tester) async {
    var round = 0;
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return round == 0 ? pageOf([note(5, title: 'First')]) : pageOf([note(6, title: 'Fresh'), note(5, title: 'First')]);
      if (r.url.path == '/notifications/unread-count/') return {'unread': 1 + round};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen(pollInterval: Duration(seconds: 5)));
    expect(find.text('Fresh'), findsNothing);

    round = 1;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Fresh'), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('shows the empty state', (tester) async {
    final harness = ShellHarness((r) => r.url.path == '/notifications/unread-count/' ? {'unread': 0} : null);
    await harness.pump(tester, const NotificationsScreen());
    expect(find.text('No notifications yet'), findsOneWidget);
    await harness.dispose(tester);
  });

  group('real shell flows', () {
    const wide = Size(1280, 900);
    final navDot = find.descendant(
      of: find.byType(AppShell),
      matching: find.byWidgetPredicate((w) => w is Container && w.constraints?.maxWidth == 9 && w.constraints?.maxHeight == 9),
    );

    Object? server(http.Request r, List<Map<String, Object?>> notes) {
      final path = r.url.path;
      if (path == '/notifications/') return pageOf(notes);
      if (path == '/notifications/unread-count/') return {'unread': notes.where((n) => n['is_read'] != true).length};
      if (path == '/notifications/read-all/') {
        for (final n in notes) {
          n['is_read'] = true;
        }
        return {};
      }
      final read = RegExp(r'^/notifications/(\d+)/read/$').firstMatch(path);
      if (read != null) {
        notes.firstWhere((n) => '${n['id']}' == read[1])['is_read'] = true;
        return {};
      }
      return null;
    }

    Future<void> openTab(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('nav dot clears after opening one notification', (tester) async {
      final notes = [note(5, title: 'New task for you', url: '/messages')];
      final harness = ShellHarness((r) => server(r, notes));
      await harness.pumpApp(tester, size: wide);
      await tester.pump();
      expect(navDot, findsOneWidget);

      await openTab(tester, 'Notifications');
      expect(navDot, findsOneWidget);
      await tester.tap(find.text('New task for you'));
      await tester.pumpAndSettle();
      await openTab(tester, 'Ports');

      expect(harness.services.unreadNotifications.value, 0);
      expect(navDot, findsNothing);
      await harness.dispose(tester);
    });

    testWidgets('nav dot clears after mark all read from the labelled button', (tester) async {
      final notes = [note(5, title: 'One'), note(4, title: 'Two')];
      final harness = ShellHarness((r) => server(r, notes));
      await harness.pumpApp(tester, size: wide);
      await tester.pump();
      expect(navDot, findsOneWidget);

      await openTab(tester, 'Notifications');
      await tester.tap(find.text('Mark all as read'));
      await tester.pumpAndSettle();
      expect(harness.where('POST', '/notifications/read-all/'), hasLength(1));
      await openTab(tester, 'Ports');

      expect(harness.services.unreadNotifications.value, 0);
      expect(navDot, findsNothing);
      await harness.dispose(tester);
    });

    testWidgets('a new notification appears as soon as the tab is reopened', (tester) async {
      final notes = [note(5, title: 'Old one')];
      final harness = ShellHarness((r) => server(r, notes));
      await harness.pumpApp(tester, size: wide);
      await openTab(tester, 'Notifications');
      await openTab(tester, 'Ports');

      final polls = harness.where('GET', '/notifications/').length;
      await tester.pump(const Duration(seconds: 65));
      await tester.pump();
      expect(harness.where('GET', '/notifications/').length, polls, reason: 'no polling while hidden');

      notes.insert(0, note(6, title: 'Brand new'));
      await openTab(tester, 'Notifications');
      expect(find.text('Brand new'), findsOneWidget);
      await harness.dispose(tester);
    });

    const internal = <(String, String?, String?)>[
      ('/ports/portxxxxxxx', 'portxxxxxxx', null),
      ('/ports/portxxxxxxx/tasks', 'portxxxxxxx', 'tasks'),
      ('/ports/portxxxxxxx/hiring', 'portxxxxxxx', 'hiring'),
      ('/ports/portxxxxxxx/members', 'portxxxxxxx', 'members'),
    ];
    for (final (url, uid, tab) in internal) {
      testWidgets('$url opens the port on the right tab', (tester) async {
        final notes = [note(5, title: 'Go there', url: url)];
        final harness = ShellHarness((r) => r.url.path == '/ports/portxxxxxxx/' ? portJson(uid: 'portxxxxxxx') : server(r, notes));
        await harness.pumpApp(tester, size: wide);
        await openTab(tester, 'Notifications');
        await tester.tap(find.text('Go there'));
        await tester.pumpAndSettle();

        final screen = tester.widget<PortScreen>(find.byType(PortScreen));
        expect(screen.uid, uid);
        expect(screen.tab, tab);
        await harness.dispose(tester);
      });
    }

    testWidgets('/messages?port=x opens that chat', (tester) async {
      final notes = [note(5, title: 'Go there', url: '/messages?port=portxxxxxxx')];
      final harness = ShellHarness((r) => server(r, notes));
      await harness.pumpApp(tester, size: wide);
      await openTab(tester, 'Notifications');
      await tester.tap(find.text('Go there'));
      await tester.pumpAndSettle();

      expect(tester.widget<MessagesScreen>(find.byType(MessagesScreen)).portUid, 'portxxxxxxx');
      await harness.dispose(tester);
    });

    testWidgets('/dashboard opens the tasks tab', (tester) async {
      final notes = [note(5, title: 'Go there', url: '/dashboard')];
      final harness = ShellHarness((r) => server(r, notes));
      await harness.pumpApp(tester, size: wide);
      await openTab(tester, 'Notifications');
      await tester.tap(find.text('Go there'));
      await tester.pumpAndSettle();

      expect(find.byType(TasksScreen), findsOneWidget);
      expect(find.byType(NotificationsScreen), findsNothing);
      await harness.dispose(tester);
    });

    for (final url in ['/earnings', '/explore', '/portfolio/reviews']) {
      testWidgets('$url opens the site', (tester) async {
        final launched = <String>[];
        const channel = MethodChannel('plugins.flutter.io/url_launcher');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
          launched.add((call.arguments as Map)['url'] as String);
          return true;
        });
        addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
        final notes = [note(5, title: 'Go there', url: url)];
        final harness = ShellHarness((r) => server(r, notes));
        await harness.pumpApp(tester, size: wide);
        await openTab(tester, 'Notifications');
        await tester.tap(find.text('Go there'));
        await tester.pumpAndSettle();

        expect(launched, ['${AppConfig.siteUrl}$url']);
        expect(find.byType(NotificationsScreen), findsOneWidget);
        await harness.dispose(tester);
      });
    }
  });

  testWidgets('a failing unread count still shows the list', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return pageOf([note(5, title: 'Still here')]);
      if (r.url.path == '/notifications/unread-count/') return jsonReply({'detail': 'boom'}, 500);
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    expect(find.text('Still here'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await harness.dispose(tester);
  });

  testWidgets('a failing list shows retry and Retry recovers', (tester) async {
    var fail = true;
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return fail ? jsonReply({'detail': 'boom'}, 500) : pageOf([note(5, title: 'Back again')]);
      if (r.url.path == '/notifications/unread-count/') return {'unread': 1};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Back again'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await harness.dispose(tester);
  });

  testWidgets('pull to refresh keeps the rows until the new page arrives', (tester) async {
    Completer<Object?>? hold;
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return hold?.future ?? pageOf([note(5, title: 'First')]);
      if (r.url.path == '/notifications/unread-count/') return {'unread': 1};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    hold = Completer();
    await tester.drag(find.text('First'), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('First'), findsOneWidget);

    hold.complete(pageOf([note(6, title: 'Fresh'), note(5, title: 'First')]));
    await tester.pumpAndSettle();
    expect(find.text('Fresh'), findsOneWidget);
    expect(find.text('First'), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('a failed pull to refresh keeps the rows and shows an error toast', (tester) async {
    var fail = false;
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return fail ? jsonReply({'detail': 'boom'}, 500) : pageOf([note(5, title: 'First')]);
      if (r.url.path == '/notifications/unread-count/') return {'unread': 1};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    fail = true;
    await tester.drag(find.text('First'), const Offset(0, 320));
    await tester.pumpAndSettle();

    expect(find.text('First'), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await harness.dispose(tester);
  });

  testWidgets('the unread filter shows its own empty state', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/notifications/') return pageOf(r.url.queryParameters['unread'] == 'true' ? [] : [note(5, title: 'Read one', read: true)]);
      if (r.url.path == '/notifications/unread-count/') return {'unread': 0};
      return null;
    });
    await harness.pump(tester, const NotificationsScreen());

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
    expect(find.text('Read one'), findsNothing);
    await harness.dispose(tester);
  });
}
