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
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/core/theme/app_theme.dart';
import 'package:portfly_app/core/widgets/app_button.dart';
import 'package:portfly_app/core/widgets/app_modal.dart';
import 'package:portfly_app/core/widgets/side_pane.dart';
import 'package:portfly_app/core/widgets/board.dart';
import 'package:portfly_app/features/tasks/data/task_models.dart';
import 'package:portfly_app/features/tasks/presentation/port_tasks_tab.dart';
import 'package:portfly_app/features/tasks/presentation/port_timers_tab.dart';
import 'package:portfly_app/features/tasks/presentation/task_images.dart';
import 'package:portfly_app/features/tasks/presentation/task_marks.dart';
import 'package:portfly_app/features/tasks/presentation/task_row.dart';
import 'package:portfly_app/features/tasks/presentation/tasks_screen.dart';
import 'package:portfly_app/l10n/l10n.dart';

import 'support/fake_images.dart';
import 'support/memory_store.dart';

Map<String, Object?> user(int id, String username, String name) => {'id': id, 'username': username, 'full_name': name, 'photo': null, 'badges': <String>[]};

final me = user(1, 'owner_one', 'Owner One');

Map<String, Object?> port({String role = 'owner', String status = 'track', bool admin = false}) => {
  'id': 7,
  'uid': 'abcdefghijk',
  'name': 'Mobile redesign',
  'desc': 'Redesign the app',
  'owner': me,
  'role': role,
  'is_admin': admin,
  'status': status,
  'deadline': null,
  'team': [
    {'user': me, 'title': 'Owner', 'role': 'owner'},
    {'user': user(2, 'member_two', 'Member Two'), 'title': 'Designer', 'role': 'member'},
  ],
};

Map<String, Object?> task(
  int id,
  String title, {
  String group = 'todo',
  String priority = 'medium',
  String status = 'task',
  int spent = 0,
  String? timer,
  List<int> who = const [1],
}) => {
  'id': id,
  'port': 7,
  'port_uid': 'abcdefghijk',
  'key': 'AB${String.fromCharCode(64 + id)}',
  'title': title,
  'desc': 'About $title',
  'type': 'task',
  'group': group,
  'priority': priority,
  'status': status,
  'level': 'normal',
  'order': id,
  'assignees': [for (final a in who) a == 1 ? me : user(2, 'member_two', 'Member Two')],
  'time_spent': spent,
  'timer_started_at': timer,
  'updated_at': '2026-11-02T10:00:00Z',
};

Map<String, Object?> page(List<Object?> results, {bool more = false}) => {
  'count': results.length,
  'next': more ? 'http://x/p/?page=2' : null,
  'previous': null,
  'results': results,
};

class Harness {
  Harness(this.handler);

  final Object? Function(http.Request request) handler;
  final List<http.Request> requests = [];
  final store = MemoryStore();

  Future<void> pump(WidgetTester tester, Widget screen, {Size size = const Size(900, 1600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store.json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': me};
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path == '/auth/me/') return http.Response(jsonEncode(me), 200, headers: {'content-type': 'application/json'});
      final body = handler(request);
      return body is http.Response ? body : http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json'});
    });
    final services = AppServices.create(storage: store, baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client)
      ..auth.restore();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: screen),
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

void main() {

  testWidgets('TasksScreen groups tasks by status and filters high priority', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/') {
        return page([
          task(1, 'Fix login bug', group: 'progress', priority: 'high'),
          task(2, 'Write release notes', group: 'review'),
          task(3, 'Plan sprint'),
          task(4, 'Ship v1', group: 'done'),
        ]);
      }
      return page([]);
    });
    await harness.pump(tester, const TasksScreen());

    expect(find.text('Fix login bug'), findsOneWidget);
    expect(find.text('Write release notes'), findsOneWidget);
    expect(find.text('Plan sprint'), findsOneWidget);
    expect(find.text('Ship v1'), findsNothing);
    final groups = find.byType(BoardGroup);
    expect(groups, findsNWidgets(3));
    expect(tester.widgetList<BoardGroup>(groups).map((g) => g.title), ['In progress', 'In review', 'To do']);
    expect(harness.where('GET', '/ports/tasks/').single.url.queryParameters['status'], 'task');
    expect(harness.where('GET', '/ports/').single.url.queryParameters['role'], 'team');

    final high = find.text('High priority');
    await tester.ensureVisible(high.first);
    await tester.pumpAndSettle();
    await tester.tap(high.first);
    await tester.pumpAndSettle();
    expect(find.text('Fix login bug'), findsOneWidget);
    expect(find.text('Write release notes'), findsNothing);

    await tester.tap(high.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').first);
    await tester.pumpAndSettle();
    expect(find.text('Ship v1'), findsOneWidget);
    expect(find.text('Fix login bug'), findsNothing);
  });

  testWidgets('TasksScreen status cell moves a task and rolls back on failure', (tester) async {
    var fail = false;
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page([task(1, 'Fix login bug')]);
      if (r.url.path == '/ports/tasks/1/' && r.method == 'PATCH') {
        if (fail) return http.Response(jsonEncode({'detail': 'Nope'}), 400, headers: {'content-type': 'application/json'});
        return task(1, 'Fix login bug', group: 'review');
      }
      return page([]);
    });
    await harness.pump(tester, const TasksScreen());

    Finder status(String label) => find.byWidgetPredicate((w) => w is StatusCell && w.label == label);
    Finder option(String label) => find.descendant(of: find.byType(AppModal), matching: find.text(label));

    await tester.tap(status('To do'));
    await tester.pumpAndSettle();
    expect(option('To do'), findsNothing);
    await tester.tap(option('In review'));
    await tester.pumpAndSettle();

    expect(jsonDecode(harness.where('PATCH', '/ports/tasks/1/').single.body), {'group': 'review'});
    expect(status('In review'), findsOneWidget);
    expect(status('To do'), findsNothing);

    fail = true;
    await tester.tap(status('In review'));
    await tester.pumpAndSettle();
    await tester.tap(option('In progress'));
    await tester.pumpAndSettle();

    final patches = harness.where('PATCH', '/ports/tasks/1/').toList();
    expect(patches, hasLength(2));
    expect(jsonDecode(patches.last.body), {'group': 'progress'});
    expect(status('In review'), findsOneWidget);
    expect(status('In progress'), findsNothing);
    expect(find.text('Nope'), findsOneWidget);
  });

  testWidgets('TasksScreen shows the port under the title at every width', (tester) async {
    Object? api(http.Request r) {
      if (r.url.path == '/ports/') return page([port(), {...port(), 'id': 8, 'uid': 'bbbbbbbbbbb', 'name': 'Landing page'}]);
      if (r.url.path == '/ports/tasks/') {
        return page([
          task(1, 'Fix login bug', spent: 5400),
          {...task(2, 'Write release notes'), 'port': 8, 'port_uid': 'bbbbbbbbbbb'},
        ]);
      }
      return page([]);
    }

    Finder portCell(String name) => find.descendant(of: find.byType(BoardRow), matching: find.text(name));

    for (final width in [390.0, 1000.0, 1440.0 + sidePaneWidth]) {
      await Harness(api).pump(tester, const TasksScreen(), size: Size(width, 1000));
      expect(tester.takeException(), isNull);
      expect(portCell('Landing page'), findsOneWidget);
      expect(tester.getTopLeft(portCell('Landing page')).dy, greaterThan(tester.getTopLeft(find.text('Write release notes')).dy));
    }
  });

  testWidgets('on a phone tasks are visible without scrolling and the Filters modal changes the list', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/') return page([task(1, 'Fix login bug', priority: 'high'), task(2, 'Write release notes')]);
      return page([]);
    });
    await harness.pump(tester, const TasksScreen(), size: const Size(390, 844));

    const bottomBar = 84.0;
    expect(tester.getBottomLeft(find.text('Fix login bug')).dy, lessThan(844 - bottomBar));
    expect(find.text('Write release notes'), findsOneWidget);
    expect(find.byType(AppModal), findsNothing);

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text('High priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(AppModal), findsNothing);
    expect(find.text('Fix login bug'), findsOneWidget);
    expect(find.text('Write release notes'), findsNothing);
  });

  testWidgets('TasksScreen quick add leaves the task unassigned in the port', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/' && r.method == 'POST') return task(9, 'Call the client', who: const []);
      return page([]);
    });
    harness.store.strings['portfly.tasks.scope'] = 'mine';
    await harness.pump(tester, const TasksScreen());

    await tester.enterText(find.byType(TextField).first, 'Call the client');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final post = harness.where('POST', '/ports/tasks/').single;
    final body = jsonDecode(post.body) as Map<String, Object?>;
    expect(body['title'], 'Call the client');
    expect(body['port'], 7);
    expect(body['assignee_ids'], isEmpty);
    expect(find.text('Call the client'), findsOneWidget);
  });

  for (final (width, height) in [(1440.0, 900.0), (390.0, 844.0)]) {
    testWidgets('task detail footer at ${width.toInt()} wide', (tester) async {
      final harness = Harness((r) {
        if (r.url.path == '/ports/') return page([port()]);
        if (r.url.path == '/ports/tasks/') return page([task(1, 'Fix login bug')]);
        if (r.url.path == '/ports/tasks/1/timers/') return <Object>[];
        return page([]);
      });
      await harness.pump(tester, const TasksScreen(), size: Size(width, height));

      await tester.tap(find.text('Fix login bug'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.byTooltip('Delete'), findsNothing);
      if (width >= 900) {
        expect(find.byType(AppModal), findsNothing);
        final edit = tester.getCenter(find.byTooltip('Edit'));
        final close = tester.getCenter(find.byTooltip('Close'));
        expect(edit.dx, lessThan(close.dx));
        expect(width - close.dx, lessThan(60));
      } else {
        final edit = find.widgetWithText(AppButton, 'Edit');
        final close = find.widgetWithText(AppButton, 'Close');
        expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(close).dx));
      }
    });
  }

  testWidgets('task delete sits in the editor and asks for a sum', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/') return page([task(1, 'Fix login bug')]);
      if (r.url.path == '/ports/tasks/1/timers/') return <Object>[];
      return page([]);
    });
    await harness.pump(tester, const TasksScreen(), size: const Size(1440, 900));

    await tester.tap(find.text('Fix login bug'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, 'Delete'));
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(AppButton, 'Delete').last;
    expect(tester.widget<AppButton>(confirm).onPressed, isNull);

    final sum = RegExp(r'(\d+) \+ (\d+)').firstMatch(tester.widget<Text>(find.textContaining('Solve to confirm')).data!)!;
    await tester.enterText(find.byType(TextField).last, '${int.parse(sum[1]!) + int.parse(sum[2]!)}');
    await tester.pump();
    expect(tester.widget<AppButton>(confirm).onPressed, isNotNull);

    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(harness.requests.where((r) => r.method == 'DELETE' && r.url.path == '/ports/tasks/1/'), hasLength(1));
    expect(find.textContaining('Solve to confirm'), findsNothing);
  });

  testWidgets('task images are shown in the detail, pasted ones upload and removed ones are deleted on save', (tester) async {
    useFakeImages();
    final dir = Directory.systemTemp.createTempSync('portfly_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final pasted = File('${dir.path}/shot.png')..writeAsBytesSync(const [1, 2, 3]);
    var bitmap = false;
    final messenger = tester.binding.defaultBinaryMessenger;
    var clipboard = [pasted.path];
    messenger.setMockMethodCallHandler(const MethodChannel('pasteboard'), (call) async {
      if (call.method == 'files') return clipboard;
      return call.method == 'image' && bitmap ? Uint8List.fromList(const [1, 2, 3]) : null;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => call.method.startsWith('Clipboard.getData') ? {'text': ' now'} : null);
    addTearDown(() {
      messenger.setMockMethodCallHandler(const MethodChannel('pasteboard'), null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
    Map<String, Object?> image(int id) => {'id': id, 'url': '/ports/tasks/1/images/$id/', 'width': 10, 'height': 10};
    final withImages = {
      ...task(1, 'Fix login bug'),
      'images': [image(4), image(5)],
    };
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/') return page([withImages]);
      if (r.url.path == '/ports/tasks/1/timers/') return <Object>[];
      if (r.url.path == '/ports/tasks/1/images/') return image(6);
      if (r.url.path == '/ports/tasks/1/images/4/') return http.Response('', 204);
      if (r.url.path == '/ports/tasks/1/') return withImages;
      return page([]);
    });
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> ctrlV() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle();
    }

    List<int> shown() => [for (final i in tester.widget<TaskImages>(find.byType(TaskImages).last).images) i.id];

    await harness.pump(tester, const TasksScreen(), size: const Size(1440, 900));
    await tester.tap(find.text('Fix login bug'));
    await settle();
    expect(shown(), [4, 5]);
    expect(find.byTooltip('Remove image'), findsNothing);

    await tester.tap(find.byTooltip('Edit'));
    await settle();
    await tester.tap(find.byTooltip('Remove image').first);
    await tester.pump();
    await ctrlV();
    expect(shown(), [5]);
    expect(tester.widget<TaskImages>(find.byType(TaskImages).last).files, [pasted.path]);

    clipboard = ['${dir.path}/spec.pdf'];
    await ctrlV();
    expect(find.textContaining('Only images can be attached'), findsOneWidget);

    clipboard = [];
    bitmap = true;
    final title = find.descendant(of: find.byType(AppModal), matching: find.byType(TextField)).first;
    await tester.tap(title);
    await tester.pump();
    final field = tester.widget<TextField>(title).controller!;
    field.selection = TextSelection.collapsed(offset: field.text.length);
    await ctrlV();
    expect(tester.widget<TaskImages>(find.byType(TaskImages).last).files, [pasted.path]);
    expect(find.text('Fix login bug now'), findsOneWidget);
    expect(harness.where('DELETE', '/ports/tasks/1/images/4/'), isEmpty);

    await tester.tap(find.widgetWithText(AppButton, 'Save'));
    await settle();
    expect(harness.where('DELETE', '/ports/tasks/1/images/4/'), hasLength(1));
    final upload = harness.where('POST', '/ports/tasks/1/images/').single;
    expect(upload.headers['content-type'], startsWith('multipart/form-data'));
    expect(latin1.decode(upload.bodyBytes), contains('name="image"; filename="shot.png"'));
    expect(shown(), [5, 6]);
    await unmount(tester);
  });

  testWidgets('TasksScreen opens the detail modal with the timer', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/') return page([port()]);
      if (r.url.path == '/ports/tasks/') return page([task(1, 'Fix login bug', spent: 300)]);
      if (r.url.path == '/ports/tasks/1/timers/') return <Object>[];
      return page([]);
    });
    await harness.pump(tester, const TasksScreen());

    await tester.tap(find.text('Fix login bug'));
    await tester.pumpAndSettle();
    expect(find.text('ABA'), findsWidgets);
    expect(find.text('About Fix login bug'), findsOneWidget);
    expect(find.text('Time spent'), findsOneWidget);
    expect(find.text('5m'), findsWidgets);
    expect(find.byTooltip('Edit'), findsOneWidget);
  });

  testWidgets('PortTasksTab quick add creates a To do task, keeps the chosen assignees and backlog adds to the backlog', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page([task(1, 'Design login')]);
      if (r.url.path == '/ports/tasks/' && r.method == 'POST') return task(9, 'Ship it', who: const [1, 2]);
      return page([]);
    });
    await harness.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: false));

    await tester.enterText(find.byType(TextField).at(1), 'Ship it');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Assignees: Unassigned'));
    await tester.pumpAndSettle();
    for (final name in ['Owner One', 'Member Two']) {
      await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text(name)));
      await tester.pump();
    }
    await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text('Done')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Assignees: Owner One, Member Two'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final body = jsonDecode(harness.where('POST', '/ports/tasks/').single.body) as Map<String, Object?>;
    expect(body, containsPair('title', 'Ship it'));
    expect(body, containsPair('status', 'task'));
    expect(body, containsPair('priority', 'medium'));
    expect(body, containsPair('type', 'task'));
    expect(body.containsKey('group'), isFalse);
    expect(body['assignee_ids'], [1, 2]);
    expect(find.text('Ship it'), findsOneWidget);
    expect(find.byTooltip('Assignees: Owner One, Member Two'), findsOneWidget);
    await unmount(tester);

    final backlog = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page([]);
      if (r.url.path == '/ports/tasks/' && r.method == 'POST') return task(10, 'Later', status: 'backlog', who: const []);
      return page([]);
    });
    await backlog.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: false, view: PortTaskView.backlog));
    await tester.enterText(find.byType(TextField).at(1), 'Later');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final later = jsonDecode(backlog.where('POST', '/ports/tasks/').single.body) as Map<String, Object?>;
    expect(later, containsPair('status', 'backlog'));
    expect(later['assignee_ids'], isEmpty);
    expect(find.text('Later'), findsOneWidget);
  });

  testWidgets('PortTasksTab table view moves a task from its status cell and rolls back on failure', (tester) async {
    var fail = false;
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page([task(1, 'Design login'), task(2, 'Old win', group: 'done')]);
      if (r.url.path == '/ports/tasks/1/' && r.method == 'PATCH') {
        if (fail) return http.Response(jsonEncode({'detail': 'Nope'}), 400, headers: {'content-type': 'application/json'});
        return task(1, 'Design login', group: 'review');
      }
      return page([]);
    });
    await harness.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: false));

    Finder status(String label) => find.widgetWithText(StatusCell, label);
    Finder option(String label) => find.descendant(of: find.byType(AppModal), matching: find.text(label));
    Finder group(String title) => find.byWidgetPredicate((w) => w is BoardGroup && w.title == title);

    expect(find.text('Old win'), findsNothing);
    expect(group('Done'), findsOneWidget);

    await tester.tap(status('To do'));
    await tester.pumpAndSettle();
    await tester.tap(option('In review'));
    await tester.pumpAndSettle();
    expect(jsonDecode(harness.where('PATCH', '/ports/tasks/1/').single.body), {'group': 'review'});
    expect(status('In review'), findsOneWidget);
    expect(group('To do'), findsNothing);
    expect(group('In review'), findsOneWidget);

    fail = true;
    await tester.tap(status('In review'));
    await tester.pumpAndSettle();
    await tester.tap(option('In progress'));
    await tester.pumpAndSettle();
    expect(harness.where('PATCH', '/ports/tasks/1/'), hasLength(2));
    expect(status('In review'), findsOneWidget);
    expect(group('In progress'), findsNothing);
  });

  testWidgets('a manager sorts a status list by priority and a member does not see the button', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') {
        return page([task(1, 'Polish icons', priority: 'low'), task(2, 'Fix login', priority: 'high'), task(3, 'Write copy')]);
      }
      if (r.url.path == '/ports/tasks/sort-by-priority/') {
        return [
          {'id': 2, 'order': 100},
          {'id': 3, 'order': 200},
          {'id': 1, 'order': 300},
        ];
      }
      return page([]);
    });
    await harness.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: false));

    List<String> titles() => [for (final row in tester.widgetList<TaskRow>(find.byType(TaskRow))) row.task.title];
    expect(titles(), ['Polish icons', 'Fix login', 'Write copy']);

    await tester.tap(find.byType(SortByPriorityButton));
    await tester.pumpAndSettle();
    expect(harness.where('POST', '/ports/tasks/sort-by-priority/'), isEmpty);
    await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text('Sort')));
    await tester.pumpAndSettle();

    expect(jsonDecode(harness.where('POST', '/ports/tasks/sort-by-priority/').single.body), {'port': 7, 'group': 'todo'});
    expect(titles(), ['Fix login', 'Write copy', 'Polish icons']);
    await unmount(tester);

    final member = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port(role: 'accepted');
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page([task(1, 'Polish icons'), task(2, 'Fix login')]);
      return page([]);
    });
    await member.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: false));
    expect(find.byType(SortByPriorityButton), findsNothing);
  });

  testWidgets('PortTasksTab shows the board columns and moves a card through the menu', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') {
        return page([task(1, 'Design login', group: 'todo'), task(2, 'Build API', group: 'progress'), task(3, 'Old idea', status: 'backlog')]);
      }
      if (r.url.path == '/ports/tasks/1/' && r.method == 'PATCH') return task(1, 'Design login', group: 'review');
      return page([]);
    });
    await harness.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: false, view: PortTaskView.board));

    expect(harness.where('GET', '/ports/tasks/').single.url.queryParameters['port'], '7');
    for (final label in ['To do', 'In progress', 'In review', 'Done']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Design login'), findsOneWidget);
    expect(find.text('Build API'), findsOneWidget);
    expect(find.text('Old idea'), findsNothing);

    await tester.tap(find.byTooltip('Move to…').first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text('In review')));
    await tester.pumpAndSettle();

    final patch = harness.where('PATCH', '/ports/tasks/1/').single;
    expect(jsonDecode(patch.body), {'group': 'review'});
  });

  group('PortBoard drag and drop', () {
    const wide = Size(1400, 900);
    final mouseOnly = TargetPlatformVariant.only(TargetPlatform.linux);

    Future<void> openBoard(WidgetTester tester, Harness harness) async {
      await harness.pump(
        tester,
        const PortTasksTab(portUid: 'abcdefghijk', readOnly: false, view: PortTaskView.board),
        size: wide,
      );
      await tester.pumpAndSettle();
    }

    Future<void> drag(WidgetTester tester, Finder card, Offset to, {bool touch = true}) async {
      final gesture = await tester.startGesture(tester.getCenter(card), kind: touch ? PointerDeviceKind.touch : PointerDeviceKind.mouse);
      if (touch) await tester.pump(const Duration(milliseconds: 220));
      await gesture.moveBy(const Offset(0, 24));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(to);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(0, 1));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpAndSettle();
      if (!touch) await gesture.removePointer();
    }

    Map<String, Object?> at(int id, String title, int order, {String group = 'todo', List<int> who = const [1]}) => {
      ...task(id, title, group: group, who: who),
      'order': order,
    };

    Object? server(http.Request r, List<Map<String, Object?>> tasks, {Object? role, bool fail = false}) {
      if (r.url.path == '/ports/abcdefghijk/') return role;
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page(tasks);
      if (r.method == 'PATCH') {
        if (fail) return http.Response(jsonEncode({'detail': 'Nope'}), 400, headers: {'content-type': 'application/json'});
        final id = int.parse(r.url.pathSegments[2]);
        return {...tasks.firstWhere((t) => t['id'] == id), ...(jsonDecode(r.body) as Map<String, Object?>)};
      }
      return page([]);
    }

    Map<String, Object?> bodyOf(Harness harness, int id) => jsonDecode(harness.where('PATCH', '/ports/tasks/$id/').single.body) as Map<String, Object?>;

    Iterable<http.Request> patches(Harness harness) => harness.requests.where((r) => r.method == 'PATCH');

    double top(WidgetTester tester, String title) => tester.getTopLeft(find.text(title)).dy;

    double left(WidgetTester tester, String title) => tester.getTopLeft(find.text(title)).dx;

    for (final touch in [true, false]) {
      testWidgets('manager drags a card to another column at the place of drop (${touch ? 'touch' : 'mouse'})', (tester) async {
        final tasks = [at(1, 'Design login', 100), at(2, 'Write copy', 200), at(3, 'Build API', 100, group: 'progress')];
        final harness = Harness((r) => server(r, tasks, role: port()));
        await openBoard(tester, harness);

        await drag(tester, find.text('Design login'), tester.getTopLeft(find.text('Build API')) - const Offset(0, 30), touch: touch);

        expect(bodyOf(harness, 1), {'group': 'progress', 'order': 50});
        expect(patches(harness), hasLength(1));
        expect(left(tester, 'Design login'), left(tester, 'Build API'));
        expect(top(tester, 'Design login'), lessThan(top(tester, 'Build API')));
      }, variant: touch ? const DefaultTestVariant() : mouseOnly);
    }

    testWidgets('manager reorders inside a column and only changed tasks are patched', (tester) async {
      final tasks = [at(1, 'First', 100), at(2, 'Second', 101), at(3, 'Third', 500)];
      final harness = Harness((r) => server(r, tasks, role: port()));
      await openBoard(tester, harness);

      await drag(tester, find.text('Third'), tester.getCenter(find.text('Second')) - const Offset(0, 30));

      expect(bodyOf(harness, 3), {'group': 'todo', 'order': 200});
      expect(bodyOf(harness, 2), {'order': 300});
      expect(harness.where('PATCH', '/ports/tasks/1/'), isEmpty);
      expect(top(tester, 'First'), lessThan(top(tester, 'Third')));
      expect(top(tester, 'Third'), lessThan(top(tester, 'Second')));
    });

    testWidgets('member drop between columns changes the group without an order', (tester) async {
      final tasks = [at(1, 'Mine', 100), at(2, 'Other', 200, group: 'progress')];
      final harness = Harness((r) => server(r, tasks, role: port(role: 'accepted')));
      await openBoard(tester, harness);

      await drag(tester, find.text('Mine'), tester.getCenter(find.text('Other')));

      expect(bodyOf(harness, 1), {'group': 'progress'});
      expect(left(tester, 'Mine'), left(tester, 'Other'));
    });

    testWidgets('member cannot reorder inside a column', (tester) async {
      final tasks = [at(1, 'Mine one', 100), at(2, 'Mine two', 200)];
      final harness = Harness((r) => server(r, tasks, role: port(role: 'accepted')));
      await openBoard(tester, harness);

      await drag(tester, find.text('Mine two'), tester.getTopLeft(find.text('Mine one')) - const Offset(0, 30));

      expect(patches(harness), isEmpty);
      expect(top(tester, 'Mine one'), lessThan(top(tester, 'Mine two')));
    });

    testWidgets('a card the member cannot move does not drag', (tester) async {
      final tasks = [
        at(1, 'Not mine', 100, who: [2]),
        at(2, 'Other', 200, group: 'progress'),
      ];
      final harness = Harness((r) => server(r, tasks, role: port(role: 'accepted')));
      await openBoard(tester, harness);

      expect(find.byType(LongPressDraggable<TaskItem>), findsOneWidget);
      await drag(tester, find.text('Not mine'), tester.getCenter(find.text('Other')));

      expect(patches(harness), isEmpty);
      expect(left(tester, 'Not mine'), lessThan(left(tester, 'Other')));
    });

    testWidgets('a failed PATCH rolls the board back', (tester) async {
      final tasks = [at(1, 'First', 100), at(2, 'Second', 101), at(3, 'Third', 500)];
      final harness = Harness((r) => server(r, tasks, role: port(), fail: true));
      await openBoard(tester, harness);
      final columnX = left(tester, 'Third');

      await drag(tester, find.text('Third'), tester.getCenter(find.text('Second')) - const Offset(0, 30));

      expect(patches(harness), hasLength(2));
      expect(top(tester, 'First'), lessThan(top(tester, 'Second')));
      expect(top(tester, 'Second'), lessThan(top(tester, 'Third')));
      expect(left(tester, 'Third'), columnX);
      expect(find.text('Nope'), findsOneWidget);
    });

    for (final touch in [true, false]) {
      testWidgets('a plain tap still opens the task (${touch ? 'touch' : 'mouse'})', (tester) async {
        final tasks = [at(1, 'Design login', 100)];
        final harness = Harness((r) => r.url.path.endsWith('/timers/') ? <Object>[] : server(r, tasks, role: port()));
        await openBoard(tester, harness);

        await tester.tap(find.text('Design login'), kind: touch ? PointerDeviceKind.touch : PointerDeviceKind.mouse);
        await tester.pumpAndSettle();

        expect(find.text('About Design login'), findsOneWidget);
        expect(patches(harness), isEmpty);
      }, variant: touch ? const DefaultTestVariant() : mouseOnly);
    }

    testWidgets('the card move button still works', (tester) async {
      final tasks = [at(1, 'Design login', 100)];
      final harness = Harness((r) => server(r, tasks, role: port()));
      await openBoard(tester, harness);

      await tester.tap(find.byTooltip('Move to…'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AppModal), matching: find.text('In review')));
      await tester.pumpAndSettle();

      expect(bodyOf(harness, 1), {'group': 'review'});
    });
  });

  testWidgets('PortTasksTab moves a card between columns by drag', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/tasks/' && r.method == 'GET') return page([task(1, 'Design login', group: 'todo')]);
      if (r.url.path == '/ports/tasks/1/' && r.method == 'PATCH') return task(1, 'Design login', group: 'done');
      return page([]);
    });
    await harness.pump(
      tester,
      const PortTasksTab(portUid: 'abcdefghijk', readOnly: false, view: PortTaskView.board),
      size: const Size(1200, 1000),
    );
    await tester.pumpAndSettle();

    final from = tester.getCenter(find.text('Design login'));
    final to = tester.getCenter(find.text('Nothing done yet.'));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(to, timeStamp: const Duration(milliseconds: 700));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final patch = harness.where('PATCH', '/ports/tasks/1/').single;
    expect(jsonDecode(patch.body), {'group': 'done', 'order': 100});
  });

  testWidgets('PortTasksTab lists the backlog and is read-only for closed ports', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port(status: 'done');
      if (r.url.path == '/ports/tasks/') return page([task(1, 'Design login'), task(3, 'Old idea', status: 'backlog')]);
      return page([]);
    });
    await harness.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: true));

    expect(find.text('New task'), findsNothing);
    expect(find.byTooltip('Move to…'), findsNothing);
    expect(find.text('This port is closed, so its tasks are read-only.'), findsOneWidget);

    await harness.pump(tester, const PortTasksTab(portUid: 'abcdefghijk', readOnly: true, view: PortTaskView.backlog));
    await tester.pumpAndSettle();
    expect(find.text('Old idea'), findsOneWidget);
    expect(find.byTooltip('Move to Tasks'), findsNothing);
  });

  testWidgets('PortTimersTab shows the summary, running timers and the log', (tester) async {
    final entry = {
      'id': 5,
      'task': 1,
      'user': me,
      'started_at': '2026-11-04T09:00:00Z',
      'ended_at': null,
      'seconds': 125,
      'is_running': true,
      'task_key': 'ABA',
      'task_title': 'Design login',
    };
    final done = {...entry, 'id': 4, 'ended_at': '2026-11-04T08:30:00Z', 'started_at': '2026-11-04T08:00:00Z', 'seconds': 1800, 'is_running': false};
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port();
      if (r.url.path == '/ports/timers/summary/') {
        return {
          'total': 3925,
          'running': [entry],
          'users': [
            {'user': me, 'seconds': 3925, 'entries': 2, 'running': true},
          ],
          'tasks': [
            {
              'task': {'id': 1, 'key': 'ABA', 'title': 'Design login', 'group': 'progress'},
              'seconds': 3925,
            },
          ],
        };
      }
      if (r.url.path == '/ports/timers/') return page([entry, done]);
      return page([]);
    });
    await harness.pump(tester, const PortTimersTab(portUid: 'abcdefghijk', readOnly: false));

    expect(find.text('Time tracked'), findsOneWidget);
    expect(find.text('1h 5m 25s'), findsWidgets);
    expect(find.text('Running now'), findsWidgets);
    expect(find.text('By member'), findsOneWidget);
    expect(find.text('By task'), findsOneWidget);
    expect(find.text('Time log'), findsOneWidget);
    expect(find.text('ABA Design login'), findsWidgets);
    expect(find.text('Pause'), findsOneWidget);
    final summary = harness.where('GET', '/ports/timers/summary/').single;
    expect(summary.url.queryParameters['port'], '7');
    expect(summary.url.queryParameters['since'], isNotNull);

    await tester.tap(find.text('All time'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(harness.where('GET', '/ports/timers/summary/').last.url.queryParameters.containsKey('since'), isFalse);
    await unmount(tester);
  });

  testWidgets('PortTimersTab shows only own time to a member', (tester) async {
    final harness = Harness((r) {
      if (r.url.path == '/ports/abcdefghijk/') return port(role: 'accepted');
      if (r.url.path == '/ports/timers/summary/') return {'total': 0, 'running': <Object>[], 'users': <Object>[], 'tasks': <Object>[]};
      return page([]);
    });
    await harness.pump(tester, const PortTimersTab(portUid: 'abcdefghijk', readOnly: false));

    expect(find.text('Only your own time is shown here'), findsOneWidget);
    expect(find.text('By member'), findsNothing);
    expect(find.text('No time tracked yet'), findsOneWidget);
  });
}
