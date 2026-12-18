import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly_app/core/layout/breakpoints.dart';
import 'package:portfly_app/core/widgets/board.dart';
import 'package:portfly_app/core/widgets/pressable.dart';
import 'package:portfly_app/features/messages/presentation/messages_screen.dart';
import 'package:portfly_app/features/notifications/presentation/notifications_screen.dart';
import 'package:portfly_app/features/ports/presentation/port_screen.dart';
import 'package:portfly_app/features/ports/presentation/ports_screen.dart';
import 'package:portfly_app/features/tasks/presentation/board_screen.dart';
import 'package:portfly_app/features/tasks/presentation/port_board.dart';
import 'package:portfly_app/features/tasks/presentation/task_detail.dart';
import 'package:portfly_app/features/tasks/presentation/tasks_screen.dart';

import 'messages_screens_test.dart' show chatApi;
import 'notifications_screen_test.dart' show note;
import 'port_board_drag_test.dart' show demoTasks, uid;
import 'support/ports_harness.dart' show portJson;
import 'support/shell_harness.dart';

const minWindow = Size(kMinWindowWidth, kMinWindowHeight);

Finder tab(String label) => find.byWidgetPredicate((w) => w is Pressable && w.semanticLabel == label);

void main() {
  final ports = [portJson(), portJson(id: 8, uid: 'bbbbbbbbbbb', name: 'Landing page', role: 'accepted', status: 'risk')];

  FutureOr<Object?> api(http.Request r) {
    final path = r.url.path;
    if (path.startsWith('/ports/messages/') || path == '/ports/documents/') return chatApi(r);
    if (path == '/ports/') return pageOf(ports);
    if (path == '/ports/$uid/') return portJson();
    if (path == '/ports/tasks/' && r.method == 'GET') return pageOf(demoTasks());
    if (path.endsWith('/timers/')) return <Object>[];
    if (path == '/notifications/') return pageOf([note(5, title: 'New task for you'), note(4, title: 'Port updated', read: true)]);
    if (path == '/notifications/unread-count/') return {'unread': 1};
    return null;
  }

  Future<ShellHarness> open(WidgetTester tester) async {
    final harness = ShellHarness(api);
    await harness.pumpApp(tester, size: minWindow);
    expect(tester.takeException(), isNull);
    return harness;
  }

  Future<void> go(WidgetTester tester, ShellHarness harness, String location) async {
    harness.router.go(location);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: location);
  }

  testWidgets('the smallest window is a desktop layout with the board offered', (tester) async {
    final harness = await open(tester);
    final context = tester.element(find.byType(TasksScreen));
    expect(context.boardWide, isTrue);
    expect(find.text('Alpha todo'), findsOneWidget);

    await tester.ensureVisible(find.text('Alpha todo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha todo'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TaskDetail), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(tab('Board'), findsOneWidget);
    await tester.tap(tab('Board'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(BoardScreen), findsOneWidget);
    expect(find.byType(PortBoard), findsOneWidget);
    expect(find.text('Delta doing'), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('ports, messages and notifications fit the smallest window', (tester) async {
    final harness = await open(tester);

    await go(tester, harness, '/ports');
    expect(find.byType(PortsScreen), findsOneWidget);
    expect(find.text('Mobile redesign'), findsWidgets);
    expect(find.text('Landing page'), findsWidgets);

    await go(tester, harness, '/messages');
    expect(find.byType(MessagesScreen), findsOneWidget);
    expect(find.text('Hello @owner_one', findRichText: true), findsOneWidget);
    expect(find.text('Write a message…'), findsOneWidget);

    await go(tester, harness, '/notifications');
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('New task for you'), findsOneWidget);
    expect(find.text('Mark all as read'), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('every port tab fits the smallest window and the port offers its board', (tester) async {
    final harness = await open(tester);
    await go(tester, harness, '/ports/$uid');
    expect(find.byType(PortScreen), findsOneWidget);
    expect(find.text('Alpha todo'), findsOneWidget);

    for (final label in ['Board', 'Backlog', 'Timers', 'Members', 'Hiring', 'Documents', 'Analytics', 'Settings', 'Tasks']) {
      final target = tab(label).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
      if (label == 'Board') {
        expect(find.byType(PortBoard), findsOneWidget);
        expect(find.text('Zeta review'), findsOneWidget);
      }
    }
    await harness.dispose(tester);
  });
}
