import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/core/platform/mini_window.dart';
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/core/theme/app_theme.dart';
import 'package:portfly_app/features/tasks/application/timer_panel.dart';
import 'package:portfly_app/features/tasks/application/timer_panel_state.dart';
import 'package:portfly_app/features/tasks/presentation/timer_panel_app.dart';
import 'package:portfly_app/l10n/l10n.dart';

import 'support/memory_store.dart';
import 'support/shell_harness.dart' show accountJson, jsonReply, pageOf;

class FakeMiniWindow extends MiniWindow {
  final opened = <MiniMessage?>[];
  final posted = <MiniMessage>[];
  int closed = 0;

  @override
  void start() {}

  @override
  Future<void> open({required Size size, required Size min, required Size max, MiniMessage? bounds}) async => opened.add(bounds);

  @override
  Future<void> close() async => closed++;

  @override
  Future<void> post(MiniMessage message) async => posted.add(message);

  @override
  Future<void> dispose() async {}

  TimerPanelState get state => TimerPanelState.fromJson(posted.last);
}

Map<String, Object?> person(int id) => {'id': id, 'username': 'u$id', 'full_name': 'User $id', 'photo': null};

Map<String, Object?> task(int id, {String group = 'progress', List<int> assignees = const [1], String status = 'task'}) => {
  'id': id,
  'port': 5,
  'port_uid': 'abc',
  'key': 'MOB-$id',
  'title': 'Task $id',
  'group': group,
  'status': status,
  'assignees': [for (final a in assignees) person(a)],
  'time_spent': id * 60,
  'timer_started_at': null,
};

Map<String, Object?> timer(int id, int taskId, {int user = 1}) => {
  'id': id,
  'task': taskId,
  'user': person(user),
  'started_at': DateTime.now().subtract(const Duration(minutes: 5)).toUtc().toIso8601String(),
  'is_running': true,
  'task_key': 'MOB-$taskId',
  'task_title': 'Task $taskId',
  'port_uid': 'abc',
  'port_name': 'Coffee shop',
};

class Setup {
  Setup() {
    final client = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      final path = request.url.path;
      if (path == '/ports/timers/') return jsonReply(pageOf(running));
      if (path == '/ports/') {
        return jsonReply(
          pageOf([
            {'id': 5, 'uid': 'abc', 'name': 'Coffee shop', 'desc': '', 'status': 'active', 'role': 'owner', 'is_admin': false, 'team': <Object?>[]},
          ]),
        );
      }
      if (path == '/ports/tasks/') {
        return jsonReply(
          pageOf([
            task(1),
            task(2, group: 'todo'),
            task(3, assignees: [9]),
            task(4, group: 'done'),
            task(6, status: 'backlog'),
          ]),
        );
      }
      final action = RegExp(r'^/ports/tasks/(\d+)/timer/(start|pause)/$').firstMatch(path);
      if (action != null) {
        final id = int.parse(action.group(1)!);
        running = action.group(2) == 'start' ? [timer(50 + id, id)] : [];
        return jsonReply(task(id));
      }
      if (path == '/auth/me/') return jsonReply(accountJson());
      return jsonReply({'unread': 0});
    });
    final store = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': accountJson()};
    services = AppServices.create(storage: store, baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client)..auth.restore();
    panel = TimerPanel(services: services, window: window, onOpen: opened.add)..start();
  }

  final requests = <String>[];
  final window = FakeMiniWindow();
  final opened = <String>[];
  List<Object?> running = const [];
  late final AppServices services;
  late final TimerPanel panel;

  Future<void> refresh() async {
    await services.refreshRunningTimers();
    await pumpEventQueue();
  }

  Future<void> post(MiniMessage message) async {
    window.onPost!(message);
    await pumpEventQueue();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('my running timer opens the panel with my open tasks only', () async {
    final s = Setup()..running = [timer(51, 1)];
    expect(s.window.opened, isEmpty);
    await s.refresh();

    expect(s.window.opened, hasLength(1));
    final state = s.window.state;
    expect(state.running, isTrue);
    expect(state.current?.key, 'MOB-1');
    expect(state.tasks.map((t) => t.key), ['MOB-1', 'MOB-2']);
    expect(state.tasks.first.port, 'Coffee shop');
  });

  test("someone else's timer does not open it", () async {
    final s = Setup()..running = [timer(51, 3, user: 9)];
    await s.refresh();
    expect(s.window.opened, isEmpty);
  });

  test('pause keeps the panel open and paused, start switches task', () async {
    final s = Setup()..running = [timer(51, 1)];
    await s.refresh();

    await s.post({'type': 'pause', 'task': 1});
    expect(s.requests, contains('POST /ports/tasks/1/timer/pause/'));
    expect(s.window.closed, 0);
    expect(s.window.state.running, isFalse);
    expect(s.window.state.current?.id, 1);
    expect(s.window.state.pausedSeconds, greaterThanOrEqualTo(299));

    await s.post({'type': 'start', 'task': 2});
    expect(s.requests, contains('POST /ports/tasks/2/timer/start/'));
    expect(s.window.state.running, isTrue);
    expect(s.window.state.current?.id, 2);
    expect(s.window.opened, hasLength(1));
  });

  test('closing hides it until the next start', () async {
    final s = Setup()..running = [timer(51, 1)];
    await s.refresh();
    await s.post({'type': 'close'});
    expect(s.window.closed, 1);

    await s.refresh();
    expect(s.window.opened, hasLength(1));

    s.running = [timer(52, 2)];
    await s.refresh();
    expect(s.window.opened, hasLength(2));
  });

  test('the setting turns it off and back on', () async {
    final s = Setup()..running = [timer(51, 1)];
    await s.refresh();
    s.services.settings.timerPanel = false;
    await pumpEventQueue();
    expect(s.window.closed, 1);

    s.services.settings.timerPanel = true;
    await pumpEventQueue();
    expect(s.window.opened, hasLength(2));
  });

  test('a task opens in its port, the window position is remembered', () async {
    final s = Setup()..running = [timer(51, 1)];
    await s.refresh();
    await s.post({'type': 'open', 'task': 2});
    expect(s.opened, ['/ports/abc?tab=tasks&task=MOB-2']);

    s.window.onBounds!({'x': 10, 'y': 20, 'width': 300, 'height': 96});
    await s.post({'type': 'close'});
    s.running = [timer(52, 2)];
    await s.refresh();
    expect(s.window.opened.last, {'x': 10, 'y': 20, 'width': 300, 'height': 96});
  });

  group('panel view', () {
    TimerPanelState state({bool running = true, int? busy}) {
      final now = DateTime.now();
      return TimerPanelState(
        dark: false,
        locale: 'en',
        current: const PanelTask(id: 1, key: 'MOB-1', title: 'Fix the payment page', port: 'Shop', portUid: 'abc', spent: 300, running: true),
        startedAt: running ? now.subtract(const Duration(minutes: 83, seconds: 45)) : null,
        pausedSeconds: 125,
        tasks: const [
          PanelTask(id: 1, key: 'MOB-1', title: 'Fix the payment page', port: 'Shop', portUid: 'abc', spent: 300, running: true),
          PanelTask(id: 2, key: 'MOB-2', title: 'Export orders', port: 'Shop', portUid: 'abc', spent: 0),
        ],
        sentAt: now,
        busy: busy,
      );
    }

    Future<List<MiniMessage>> pump(WidgetTester tester, Size size, TimerPanelState state) async {
      final posted = <MiniMessage>[];
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TimerPanelView(state: state, onPost: posted.add, onWindow: (method, [arguments]) async {}),
        ),
      );
      return posted;
    }

    testWidgets('small shows only the clock, large lists my tasks', (tester) async {
      await pump(tester, const Size(200, 56), state());
      expect(find.text('1:23:45'), findsOneWidget);
      expect(find.text('MOB-1  Fix the payment page'), findsNothing);

      await pump(tester, const Size(340, 400), state());
      expect(find.text('MOB-1  Fix the payment page'), findsOneWidget);
      expect(find.text('Export orders'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('hover shows the buttons that pause, switch and close', (tester) async {
      final posted = await pump(tester, const Size(340, 400), state());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(100, 30));
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('Pause').first);
      await tester.tap(find.bySemanticsLabel('Start'));
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.tap(find.text('Export orders'));
      expect(posted, [
        {'type': 'pause', 'task': 1},
        {'type': 'start', 'task': 2},
        {'type': 'close'},
        {'type': 'open', 'task': 2},
      ]);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('paused shows the stopped time and resumes', (tester) async {
      final posted = await pump(tester, const Size(300, 96), state(running: false));
      expect(find.text('0:02:05'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(100, 30));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Resume'));
      expect(posted, [
        {'type': 'start', 'task': 1},
      ]);
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
