import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly_app/app/shell/app_scaffold.dart';
import 'package:portfly_app/app/shell/app_shell.dart';
import 'package:portfly_app/features/notifications/presentation/notifications_screen.dart';
import 'package:portfly_app/features/ports/presentation/ports_screen.dart';
import 'package:portfly_app/features/tasks/presentation/tasks_screen.dart';

import 'support/shell_harness.dart';

const tabs = ['Tasks', 'Ports', 'Messages', 'Notifications'];

Widget? bottomBar(WidgetTester tester) =>
    tester.widget<Scaffold>(find.descendant(of: find.byType(AppShell), matching: find.byType(Scaffold)).first).bottomNavigationBar;

Object? api(http.Request request) => request.url.path == '/notifications/unread-count/' ? {'unread': 0} : null;

void main() {
  testWidgets('wide screen uses the top nav without a bottom bar', (tester) async {
    final harness = ShellHarness(api);
    await harness.pumpApp(tester, size: const Size(1280, 800));

    expect(find.byType(TasksScreen), findsOneWidget);
    expect(bottomBar(tester), isNull);
    expect(find.byType(AppTopBar), findsNothing);
    for (final tab in tabs) {
      expect(find.text(tab), findsOneWidget, reason: tab);
    }
    expect(find.text('New port'), findsNothing);

    await tester.tap(find.text('Ports'));
    await tester.pumpAndSettle();
    expect(find.byType(PortsScreen), findsOneWidget);
    expect(find.text('New port'), findsWidgets);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byType(PortsScreen), findsNothing);
    await harness.dispose(tester);
  });

  testWidgets('narrow top nav shows icons with tooltips when labels do not fit', (tester) async {
    final harness = ShellHarness(api);
    await harness.pumpApp(tester, size: const Size(700, 900));

    expect(tester.takeException(), isNull);
    expect(bottomBar(tester), isNull);
    for (final tab in tabs) {
      expect(find.text(tab), findsNothing, reason: tab);
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
      expect(find.bySemanticsLabel(tab), findsOneWidget, reason: tab);
    }

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('phone uses the bottom bar and switches tabs', (tester) async {
    final harness = ShellHarness(api);
    await harness.pumpApp(tester, size: const Size(390, 844));

    final bar = bottomBar(tester);
    expect(bar, isNotNull);
    Finder inBar(String text) => find.descendant(of: find.byWidget(bar!), matching: find.text(text));
    for (final tab in tabs) {
      expect(inBar(tab), findsOneWidget, reason: tab);
    }
    expect(find.descendant(of: find.byWidget(bar!), matching: find.bySemanticsLabel('New port')), findsOneWidget);
    expect(find.byType(TasksScreen), findsOneWidget);

    await tester.tap(inBar('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byType(TasksScreen), findsNothing);
    expect(find.descendant(of: find.byType(AppTopBar), matching: find.text('Notifications')), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('unread chats put a dot on the Messages tab', (tester) async {
    final harness = ShellHarness(
      (r) => r.url.path == '/ports/messages/unread/'
          ? {
              'ports': {'5': 3},
            }
          : api(r),
    );
    await harness.pumpApp(tester, size: const Size(1280, 800));
    expect(harness.services.unreadMessages.value, 3);
    await harness.dispose(tester);
  });
}
