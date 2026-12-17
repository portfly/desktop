import 'dart:async';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly_app/core/icons/app_icon.dart';
import 'package:portfly_app/core/widgets/app_modal.dart';
import 'package:portfly_app/core/widgets/board.dart';
import 'package:portfly_app/core/widgets/display.dart';
import 'package:portfly_app/core/widgets/pressable.dart';
import 'package:portfly_app/core/widgets/selection.dart';
import 'package:portfly_app/features/ports/presentation/port_screen.dart';
import 'package:portfly_app/features/ports/presentation/ports_screen.dart';
import 'package:portfly_app/features/tasks/presentation/port_tasks_tab.dart';

import 'support/fake_images.dart';
import 'support/ports_harness.dart';
import 'support/shell_harness.dart';

Finder statusCell(String label) => find.widgetWithText(StatusCell, label);

Finder boardGroup(String title) => find.byWidgetPredicate((w) => w is BoardGroup && w.title == title);

Finder inModal(String text) => find.descendant(of: find.byType(AppModal), matching: find.text(text));

Map<String, Object?> invitationJson(int id, int userId, String portName) => {
  'id': id,
  'port': 20 + id,
  'port_uid': 'invited$id',
  'port_name': portName,
  'user': userJson(userId, 'user_$userId', 'User $userId'),
  'status': 'invited',
  'title': 'QA engineer',
  'currency': 'USD',
  'created_at': '2030-01-02T10:00:00Z',
};

void main() {
  Object? listApi(http.Request request) {
    if (request.url.path == '/ports/') {
      final status = request.url.queryParameters['status'];
      final all = [portJson(), portJson(id: 8, uid: 'bbbbbbbbbbb', name: 'Landing page', role: 'accepted', status: 'risk')];
      return page(status == null ? all : all.where((p) => p['status'] == status).toList());
    }
    return page([]);
  }

  testWidgets('PortsScreen lists ports on a phone without status chips', (tester) async {
    final harness = PortsHarness(listApi);
    await harness.pump(tester, const Scaffold(body: PortsScreen()), size: const Size(420, 900));

    expect(find.text('Mobile redesign'), findsOneWidget);
    expect(find.text('Landing page'), findsOneWidget);
    expect(find.textContaining('3 open tasks'), findsWidgets);
    expect(harness.requests.first.url.queryParameters['role'], 'team');
    expect(find.byType(ChipGroup<String>), findsNothing);
  });

  testWidgets('PortsScreen filters by status on a wide screen', (tester) async {
    final harness = PortsHarness(listApi);
    await harness.pump(tester, const Scaffold(body: PortsScreen()), size: const Size(1400, 900));

    final risk = find.descendant(of: find.byType(ChipGroup<String>), matching: find.text('At risk'));
    await tester.ensureVisible(risk);
    await tester.pumpAndSettle();
    await tester.tap(risk);
    await tester.pumpAndSettle();
    expect(harness.requests.last.url.queryParameters['status'], 'risk');
    expect(find.text('Mobile redesign'), findsNothing);
    expect(find.descendant(of: find.byType(BoardRow), matching: find.text('Landing page')), findsOneWidget);
  });

  testWidgets('the completed group starts collapsed and the Completed filter opens it', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/') {
        final done = portJson(id: 9, uid: 'ccccccccccc', name: 'Old port', status: 'done');
        return page(request.url.queryParameters['status'] == 'done' ? [done] : [portJson(), done]);
      }
      return page([]);
    });
    await harness.pump(tester, const Scaffold(body: PortsScreen()), size: const Size(1400, 900));

    expect(boardGroup('Completed'), findsOneWidget);
    expect(find.text('Old port'), findsNothing);

    final completed = find.descendant(of: find.byType(ChipGroup<String>), matching: find.text('Completed'));
    await tester.ensureVisible(completed);
    await tester.pumpAndSettle();
    await tester.tap(completed);
    await tester.pumpAndSettle();
    expect(find.text('Old port'), findsOneWidget);
  });

  testWidgets('owner changes the status from the row', (tester) async {
    final gate = Completer<Object?>();
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/') return page([portJson()]);
      if (request.url.path == '/ports/abcdefghijk/' && request.method == 'PATCH') return gate.future;
      return page([]);
    });
    await harness.pump(tester, const Scaffold(body: PortsScreen()));

    expect(boardGroup('On track'), findsOneWidget);
    await tester.tap(statusCell('On track'));
    await tester.pumpAndSettle();
    expect(inModal('On track'), findsOneWidget);
    expect(inModal('In review'), findsOneWidget);
    expect(inModal('Completed'), findsNothing);

    await tester.tap(inModal('At risk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final patch = harness.requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.url.path, '/ports/abcdefghijk/');
    expect(jsonDecode(patch.body), {'status': 'risk'});
    expect(statusCell('At risk'), findsOneWidget);
    expect(boardGroup('At risk'), findsOneWidget);
    expect(boardGroup('On track'), findsNothing);

    gate.complete(portJson(status: 'risk', name: 'Mobile redesign v2'));
    await tester.pumpAndSettle();
    expect(find.text('Mobile redesign v2'), findsOneWidget);
    expect(statusCell('At risk'), findsOneWidget);
    expect(statusCell('On track'), findsNothing);
  });

  testWidgets('a failed status change rolls back', (tester) async {
    final gate = Completer<Object?>();
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/') return page([portJson()]);
      if (request.url.path == '/ports/abcdefghijk/' && request.method == 'PATCH') return gate.future;
      return page([]);
    });
    await harness.pump(tester, const Scaffold(body: PortsScreen()));

    await tester.tap(statusCell('On track'));
    await tester.pumpAndSettle();
    await tester.tap(inModal('At risk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(statusCell('At risk'), findsOneWidget);

    gate.complete(jsonResponse({'detail': 'Nope'}, 400));
    await tester.pumpAndSettle();

    expect(harness.requests.where((r) => r.method == 'PATCH'), hasLength(1));
    expect(statusCell('On track'), findsOneWidget);
    expect(statusCell('At risk'), findsNothing);
    expect(boardGroup('On track'), findsOneWidget);
    expect(boardGroup('At risk'), findsNothing);
    expect(find.text('Nope'), findsOneWidget);
  });

  for (final (name, port) in [('a member', portJson(role: 'accepted')), ('a closed port', portJson(status: 'done'))]) {
    final label = port['status'] == 'done' ? 'Completed' : 'On track';

    testWidgets('the status cell of $name is not tappable', (tester) async {
      final harness = PortsHarness((request) => request.url.path == '/ports/' ? page([port]) : page([]));
      await harness.pump(tester, const Scaffold(body: PortsScreen()));
      if (label == 'Completed') {
        await tester.tap(find.descendant(of: boardGroup(label), matching: find.text(label)).first);
        await tester.pumpAndSettle();
      }

      expect(find.descendant(of: statusCell(label), matching: find.byType(Pressable)), findsNothing);
      await tester.tap(statusCell(label));
      await tester.pumpAndSettle();

      expect(find.byType(AppModal), findsNothing);
      expect(harness.requests.where((r) => r.method == 'PATCH'), isEmpty);
      expect(find.text('port page'), findsOneWidget);
    });
  }

  testWidgets('the invitation banner shows my invitation only and goes away once accepted', (tester) async {
    var answered = false;
    final harness = ShellHarness((request) {
      final path = request.url.path;
      if (path == '/ports/members/') return pageOf(answered ? [] : [invitationJson(11, 1, 'Mine port'), invitationJson(12, 5, 'Other port')]);
      if (path == '/ports/members/11/accept/') {
        answered = true;
        return invitationJson(11, 1, 'Mine port');
      }
      if (path == '/ports/') return pageOf(answered ? [portJson(id: 31, uid: 'invited11xx', name: 'Mine port', role: 'accepted')] : []);
      return null;
    });
    await harness.pump(tester, const Scaffold(body: PortsScreen()));

    expect(harness.where('GET', '/ports/members/').single.url.queryParameters['status'], 'invited');
    expect(find.text('You are invited to Mine port'), findsOneWidget);
    expect(find.text('QA engineer'), findsOneWidget);
    expect(find.text('You are invited to Other port'), findsNothing);
    expect(find.text('Accept'), findsOneWidget);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(harness.where('POST', '/ports/members/11/accept/'), hasLength(1));
    expect(harness.where('POST', '/ports/members/12/accept/'), isEmpty);
    expect(harness.where('GET', '/ports/members/'), hasLength(2));
    expect(find.text('You are invited to Mine port'), findsNothing);
    expect(find.text('Accept'), findsNothing);
    expect(find.text('Mine port'), findsOneWidget);
    await harness.dispose(tester);
  });

  testWidgets('collapsing a group hides its rows', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/') return page([portJson(), portJson(id: 8, uid: 'bbbbbbbbbbb', name: 'Landing page', status: 'risk')]);
      return page([]);
    });
    await harness.pump(tester, const Scaffold(body: PortsScreen()));

    final header = find.descendant(of: boardGroup('On track'), matching: find.text('On track')).first;
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.text('Mobile redesign'), findsNothing);
    expect(find.text('Landing page'), findsOneWidget);
    expect(boardGroup('On track'), findsOneWidget);

    await tester.tap(find.descendant(of: boardGroup('On track'), matching: find.text('On track')).first);
    await tester.pumpAndSettle();
    expect(find.text('Mobile redesign'), findsOneWidget);
  });

  testWidgets('PortsScreen opens the create screen', (tester) async {
    final harness = PortsHarness((request) => page([]));
    await harness.pump(tester, const Scaffold(body: PortsScreen()));

    expect(find.text('No ports here'), findsOneWidget);
    await tester.tap(find.text('New port').first);
    await tester.pumpAndSettle();
    expect(find.text('new port page'), findsOneWidget);
  });

  testWidgets('PortScreen shows every tab to the owner', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson();
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'), size: const Size(1200, 1000));

    expect(find.text('Mobile redesign'), findsWidgets);
    final tabs = ['Tasks', 'Board', 'Backlog', 'Timers', 'Members', 'Hiring', 'Documents', 'Analytics', 'Settings'];
    final starts = [for (final tab in tabs) tester.getTopLeft(find.text(tab).first).dx];
    expect(starts, orderedEquals([...starts]..sort()));
    expect(find.text('ABOUT THIS PORT'), findsOneWidget);
    expect(find.text('1\u00A0500 USD'), findsWidgets);
  });

  testWidgets('a visitor sees the board tasks and opens a description', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson(role: null);
      if (request.url.path == '/ports/abcdefghijk/tasks/') {
        return page([
          {'key': 'ABC', 'title': 'Draw the login screen', 'desc': 'Figma frames\nfor iOS', 'type': 'story', 'group': 'progress', 'priority': 'high', 'level': 'hard', 'done_at': null},
          {'key': 'XYZ', 'title': 'Fix the header', 'desc': '', 'type': 'bug', 'group': 'done', 'priority': 'low', 'level': 'easy', 'done_at': '2030-01-02T10:00:00Z'},
        ]);
      }
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'), size: const Size(1200, 1000));

    expect(find.text('Draw the login screen'), findsOneWidget);
    expect(find.text('Fix the header'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Figma frames\nfor iOS'), findsNothing);
    expect(harness.requests.where((r) => r.url.path == '/ports/tasks/'), isEmpty);

    await tester.tap(find.text('Draw the login screen'));
    await tester.pumpAndSettle();
    expect(find.text('Figma frames\nfor iOS'), findsOneWidget);
  });

  testWidgets('a visitor still sees the port when its tasks fail to load', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson(role: null);
      if (request.url.path == '/ports/abcdefghijk/tasks/') return jsonResponse({'detail': 'Not found.'}, 404);
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'), size: const Size(1200, 1000));

    expect(find.text('About this port'), findsOneWidget);
    expect(find.text('Tasks'), findsNothing);
  });

  testWidgets('PortScreen opens on Tasks by default', (tester) async {
    final harness = PortsHarness((request) => request.url.path == '/ports/abcdefghijk/' ? portJson() : page([]));
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'));

    expect(find.byType(PortTasksTab), findsOneWidget);
    expect(find.text('About this port'), findsNothing);
    expect(harness.requests.where((r) => r.url.path == '/ports/tasks/'), isNotEmpty);
  });

  testWidgets('owner changes the status from the port header', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson(status: request.method == 'PATCH' ? 'risk' : 'track');
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'));

    await tester.tap(statusCell('On track'));
    await tester.pumpAndSettle();
    expect(inModal('Completed'), findsNothing);
    await tester.tap(inModal('At risk'));
    await tester.pumpAndSettle();

    final patch = harness.requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.url.path, '/ports/abcdefghijk/');
    expect(jsonDecode(patch.body), {'status': 'risk'});
    expect(statusCell('At risk'), findsOneWidget);
    expect(harness.services!.portsChanged.value, 1);
  });

  testWidgets('a member cannot change the status from the port header', (tester) async {
    final harness = PortsHarness((request) => request.url.path == '/ports/abcdefghijk/' ? portJson(role: 'accepted') : page([]));
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'));

    expect(find.descendant(of: statusCell('On track'), matching: find.byType(Pressable)), findsNothing);
  });

  testWidgets('PortScreen hides owner tabs from a member and marks closed ports read-only', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson(role: 'accepted', status: 'done');
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'));

    expect(find.text('Members'), findsWidgets);
    expect(find.text('Hiring'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Analytics'), findsNothing);
    expect(find.text('This port is closed. Its history stays read-only.'), findsOneWidget);
  });

  testWidgets('PortScreen shows the job post to a visitor', (tester) async {
    final harness = PortsHarness((request) => request.url.path == '/ports/abcdefghijk/' ? portJson(role: null) : page([]));
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'));

    expect(find.text('Request to join'), findsOneWidget);
    expect(find.text('Designer'), findsOneWidget);
    expect(find.text('Tasks'), findsNothing);
  });

  testWidgets('Members tab lists the team and loads pending invitations for the owner', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson();
      if (request.url.path == '/ports/members/') {
        return request.url.queryParameters['status'] == 'invited'
            ? page([
                {
                  'id': 9,
                  'user': userJson(5, 'invited_five', 'Invited Five'),
                  'status': 'invited',
                  'title': 'QA',
                  'currency': 'USD',
                  'created_at': '2030-01-02T10:00:00Z',
                },
              ])
            : page([
                {'id': 4, 'user': userJson(2, 'member_two', 'Member Two'), 'status': 'accepted', 'title': 'Designer', 'currency': 'USD', 'amount': '500.00'},
              ]);
      }
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk', tab: 'members'));

    expect(find.text('Member Two'), findsOneWidget);
    expect(find.text('Invited Five'), findsOneWidget);
    expect(find.text('Pending invitations'), findsOneWidget);
    expect(find.textContaining('agreed 500'), findsOneWidget);
    expect(find.text('Invite member'), findsOneWidget);
  });

  testWidgets('Hiring board keeps a long offer badge inside its narrow column', (tester) async {
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson();
      if (request.url.path == '/ports/members/') {
        return page([
          {
            'id': 4,
            'user': userJson(3, 'asker_three', 'Asker Three'),
            'status': 'candidate',
            'title': 'Dev',
            'currency': 'USD',
            'offer': {'id': 1, 'amount': '2400.00', 'note': '', 'created_at': '2030-01-02T10:00:00Z'},
          },
        ]);
      }
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk', tab: 'hiring'), size: const Size(900, 900));

    expect(tester.takeException(), isNull);
    expect(find.byType(StatusBadge), findsWidgets);
  });

  testWidgets('a document image opens the viewer without launching the file', (tester) async {
    useFakeImages();
    final launches = <MethodCall>[];
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, (call) async {
      launches.add(call);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, null));
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson();
      if (request.url.path == '/ports/documents/') {
        return page([
          {
            'id': 1,
            'key': 'MFR',
            'name': 'photo.png',
            'kind': 'image',
            'size': 2048,
            'extension': 'png',
            'url': '/ports/documents/1/download/',
            'user': userJson(1, 'owner_one', 'Owner One'),
            'created_at': '2030-01-02T10:00:00Z',
          },
        ]);
      }
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk', tab: 'documents'));

    await tester.tap(find.text('photo.png'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage)).imageUrl, endsWith('/ports/documents/1/download/?inline=1'));
    expect(launches, isEmpty);
    expect(harness.requests.where((r) => r.url.path == '/ports/documents/1/download/'), isEmpty);
  });

  testWidgets('Download on an image document fetches and launches the file instead of the viewer', (tester) async {
    final launched = <String>[];
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, (call) async {
      launched.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, null));
    final harness = PortsHarness((request) {
      if (request.url.path == '/ports/abcdefghijk/') return portJson();
      if (request.url.path == '/ports/documents/1/download/') return http.Response.bytes([1, 2, 3], 200);
      if (request.url.path == '/ports/documents/') {
        return page([
          {
            'id': 1,
            'key': 'MFR',
            'name': 'photo.png',
            'kind': 'image',
            'size': 2048,
            'extension': 'png',
            'url': '/ports/documents/1/download/',
            'user': userJson(1, 'owner_one', 'Owner One'),
            'created_at': '2030-01-02T10:00:00Z',
          },
        ]);
      }
      return page([]);
    });
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk', tab: 'documents'));

    await tester.tap(find.byWidgetPredicate((w) => w is AppIcon && w.icon == AppIcons.download));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 20));
    }

    final download = harness.requests.singleWhere((r) => r.url.path == '/ports/documents/1/download/');
    expect(download.url.queryParameters, isEmpty);
    expect(launched, hasLength(1));
    expect(launched.single, endsWith('photo.png'));
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  for (final tab in ['hiring', 'documents', 'settings', 'analytics']) {
    testWidgets('Owner tab $tab renders its data', (tester) async {
      final harness = PortsHarness((request) {
        final path = request.url.path;
        if (path == '/ports/abcdefghijk/') return portJson();
        if (path == '/ports/members/') {
          return page([
            {
              'id': 4,
              'user': userJson(3, 'asker_three', 'Asker Three'),
              'status': 'request',
              'title': 'Dev',
              'note': 'I can help',
              'bid': '300.00',
              'days': 5,
              'currency': 'USD',
            },
          ]);
        }
        if (path == '/ports/documents/') {
          return page([
            {
              'id': 1,
              'key': 'MFR',
              'name': 'spec.pdf',
              'kind': 'pdf',
              'size': 2048,
              'extension': 'pdf',
              'url': '/ports/documents/1/download/',
              'user': userJson(1, 'owner_one', 'Owner One'),
              'created_at': '2030-01-02T10:00:00Z',
            },
          ]);
        }
        if (path == '/ports/payments/') {
          return page([
            {'id': 1, 'amount': '1500.00', 'currency': 'USD', 'status': 'pending', 'created_at': '2030-01-02T10:00:00Z'},
          ]);
        }
        return page([]);
      });
      await harness.pump(tester, PortScreen(uid: 'abcdefghijk', tab: tab));

      switch (tab) {
        case 'hiring':
          expect(find.text('Asker Three'), findsOneWidget);
          expect(find.text('Add to candidates'), findsWidgets);
        case 'documents':
          expect(find.text('spec.pdf'), findsOneWidget);
          expect(find.text('#MFR'), findsOneWidget);
        case 'settings':
          expect(find.text('General'), findsOneWidget);
          expect(find.text('Job post'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text('Review and close'),
            300,
            scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
          );
          expect(find.text('Review and close'), findsOneWidget);
        case 'analytics':
          expect(find.text('Hiring funnel'), findsOneWidget);
          expect(find.text('25%'), findsWidgets);
      }
    });
  }
}
