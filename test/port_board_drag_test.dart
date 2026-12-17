import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly_app/core/icons/app_icon.dart';
import 'package:portfly_app/features/tasks/presentation/port_board.dart';
import 'package:portfly_app/features/tasks/presentation/task_detail.dart';

import 'support/ports_harness.dart' show portJson;
import 'support/shell_harness.dart';

const uid = 'abcdefghijk';
const titles = ['Alpha todo', 'Beta todo', 'Gamma todo', 'Delta doing', 'Epsilon doing', 'Zeta review', 'Eta done'];

Map<String, Object?> taskJson(int id, String title, String group, int order, {String? timer, int spent = 0}) => {
  'id': id,
  'port': 7,
  'port_uid': uid,
  'key': 'K${String.fromCharCode(64 + id)}Z',
  'title': title,
  'desc': 'About $title',
  'type': 'task',
  'group': group,
  'priority': 'medium',
  'status': 'task',
  'level': 'normal',
  'order': order,
  'assignees': [
    {'id': 1, 'username': 'ali', 'full_name': 'Ali Karimov', 'photo': null, 'badges': <String>[]},
  ],
  'time_spent': spent,
  'timer_started_at': timer,
  'updated_at': '2026-11-02T10:00:00Z',
};

List<Map<String, Object?>> demoTasks({String? timer}) => [
  taskJson(1, titles[0], 'todo', 100, timer: timer, spent: timer == null ? 0 : 60),
  taskJson(2, titles[1], 'todo', 200),
  taskJson(3, titles[2], 'todo', 300),
  taskJson(4, titles[3], 'progress', 100),
  taskJson(5, titles[4], 'progress', 200),
  taskJson(6, titles[5], 'review', 100),
  taskJson(7, titles[6], 'done', 100),
];

class Board {
  Board(this.tester, this.tasks, {this.gate});

  final WidgetTester tester;
  final List<Map<String, Object?>> tasks;
  final Completer<void>? Function()? gate;
  final errors = <String>[];
  final frameTimers = <Timer>[];
  late final ShellHarness harness;
  late final TestGesture mouse;

  FutureOr<Object?> api(http.Request r) async {
    final path = r.url.path;
    if (path == '/ports/$uid/') return portJson();
    if (path == '/notifications/unread-count/') return {'unread': 0};
    if (path == '/ports/tasks/' && r.method == 'GET') return pageOf(tasks);
    if (path.endsWith('/timers/')) return <Object>[];
    if (r.method == 'PATCH' && path.startsWith('/ports/tasks/')) {
      final hold = gate?.call();
      if (hold != null) await hold.future;
      final id = int.parse(r.url.pathSegments[2]);
      final task = tasks.firstWhere((t) => t['id'] == id);
      task.addAll((jsonDecode(r.body) as Map).cast<String, Object?>());
      return task;
    }
    return null;
  }

  Future<void> open(Size size) async {
    harness = ShellHarness(api);
    await harness.pumpApp(tester, size: size);
    unawaited(harness.router.push('/ports/$uid'));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is AppIcon && w.icon == AppIcons.columns).first);
    await tester.pumpAndSettle();
    mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(2, 2));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(const Offset(8, 8));
    await tester.pump();
  }

  Offset center(String title) => tester.getCenter(find.text(title));

  Future<void> hover(Offset at) async {
    await mouse.moveTo(at);
    await tester.pump(const Duration(milliseconds: 16));
  }

  Future<void> press(String title) async {
    await hover(center(title));
    await mouse.down(center(title));
    await tester.pump(const Duration(milliseconds: 16));
  }

  Future<void> glide(Offset to, {double step = 18}) async {
    var at = mouseAt;
    while ((to - at).distance > step) {
      at += (to - at) / (to - at).distance * step;
      await mouse.moveTo(at);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await mouse.moveTo(to);
    await tester.pump(const Duration(milliseconds: 16));
    mouseAt = to;
  }

  Offset mouseAt = Offset.zero;

  Future<void> drag(String title, Offset to, {double step = 18}) async {
    await press(title);
    mouseAt = center(title);
    await glide(to, step: step);
    await mouse.up();
    await tester.pump();
  }

  Future<void> assertClean(String when) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(errors, isEmpty, reason: '$when: ${errors.join('\n')}');
    expect(tester.takeException(), isNull, reason: when);
    expect(find.byKey(const ValueKey('slot')), findsNothing, reason: '$when: slot left');
    expect(frameTimers.where((t) => t.isActive), isEmpty, reason: '$when: scroll timer running');
    for (final t in tasks) {
      expect(find.text(t['title']! as String), findsOneWidget, reason: '$when: ${t['title']} hidden or duplicated');
    }
    expect(find.byType(TaskDetail), findsNothing, reason: '$when: detail opened');
  }

  double column(String title) => tester.getTopLeft(find.text(title)).dx;

  double top(String title) => tester.getTopLeft(find.text(title)).dy;

  String? groupOf(String title) => tasks.firstWhere((t) => t['title'] == title)['group'] as String?;
}

void scenario(String name, Future<void> Function(Board board, Size size) body, {List<Map<String, Object?>> Function()? tasks, Completer<void>? Function()? gate}) {
  for (final size in const [Size(1440, 900), Size(1024, 768)]) {
    testWidgets('$name at ${size.width.toInt()}', (tester) async {
      final old = FlutterError.onError;
      final board = Board(tester, tasks?.call() ?? demoTasks(), gate: gate);
      FlutterError.onError = (details) {
        board.errors.add('${details.exceptionAsString()} ${details.context ?? ''}');
        debugPrint('CAUGHT ${details.exceptionAsString()}\nCONTEXT ${details.context}\nSTACK ${details.stack}');
      };
      addTearDown(() => FlutterError.onError = old);
      final spec = ZoneSpecification(
        createPeriodicTimer: (self, parent, zone, period, callback) {
          final timer = parent.createPeriodicTimer(zone, period, callback);
          if (period == const Duration(milliseconds: 16)) board.frameTimers.add(timer);
          return timer;
        },
      );
      await Zone.current.fork(specification: spec).run(() async {
        await board.open(size);
        await body(board, size);
        await board.harness.dispose(tester);
      });
      FlutterError.onError = old;
      expect(board.errors, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  }
}

void main() {
  scenario('slow drag across all four columns then drop', (b, size) async {
    final y = b.center('Zeta review').dy;
    await b.press('Alpha todo');
    b.mouseAt = b.center('Beta todo') - const Offset(0, 123);
    await b.glide(Offset(b.column('Zeta review') + 60, y), step: 8);
    await b.glide(Offset(size.width - 20, y), step: 8);
    for (var i = 0; i < 40; i++) {
      await tester(b).pump(const Duration(milliseconds: 16));
    }
    await b.mouse.up();
    await tester(b).pump();
    await b.assertClean('across columns');
    expect(b.groupOf('Alpha todo'), 'done');
  });

  scenario('drop back in the same column above and below', (b, _) async {
    await b.drag('Gamma todo', b.center('Alpha todo') - const Offset(0, 40));
    await b.assertClean('above');
    expect(b.top('Gamma todo'), lessThan(b.top('Alpha todo')));
    await b.drag('Gamma todo', b.center('Beta todo') + const Offset(0, 90));
    await b.assertClean('below');
    expect(b.top('Gamma todo'), greaterThan(b.top('Beta todo')));
    await b.drag('Beta todo', b.center('Beta todo') + const Offset(0, 30));
    await b.assertClean('same place');
  });

  scenario('drop outside any column', (b, _) async {
    await b.drag('Alpha todo', const Offset(300, 20));
    await b.assertClean('outside');
    expect(b.groupOf('Alpha todo'), 'todo');
    expect(b.harness.requests.where((r) => r.method == 'PATCH'), isEmpty);
    await b.drag('Beta todo', b.center('Delta doing'));
    await b.assertClean('next drag still works');
    expect(b.groupOf('Beta todo'), 'progress');
  });

  scenario('two quick drags in a row', (b, _) async {
    await b.drag('Alpha todo', b.center('Delta doing'), step: 60);
    await b.drag('Beta todo', b.center('Delta doing'), step: 60);
    await b.assertClean('quick');
    expect(b.groupOf('Alpha todo'), 'progress');
    expect(b.groupOf('Beta todo'), 'progress');
  });

  final holds = <Completer<void>>[];
  scenario('drag while a PATCH is pending', (b, _) async {
    await b.drag('Alpha todo', b.center('Delta doing'));
    await tester(b).pump();
    expect(holds, hasLength(1));
    await b.drag('Beta todo', b.center('Zeta review'));
    await tester(b).pump();
    await b.assertClean('pending');
    expect(holds, hasLength(2));
    for (final hold in holds) {
      hold.complete();
    }
    holds.clear();
    await tester(b).pumpAndSettle();
    await b.assertClean('completed');
    expect(b.groupOf('Alpha todo'), 'progress');
    expect(b.groupOf('Beta todo'), 'review');
    expect(b.column('Alpha todo'), b.column('Delta doing'));
    expect(b.column('Beta todo'), b.column('Zeta review'));
  }, gate: () {
    final hold = Completer<void>();
    holds.add(hold);
    return hold;
  });

  scenario('drag with a running timer on a card', (b, _) async {
    await b.press('Alpha todo');
    b.mouseAt = b.center('Beta todo') - const Offset(0, 123);
    await b.glide(b.center('Delta doing'), step: 6);
    await tester(b).pump(const Duration(seconds: 2));
    await b.mouse.up();
    await tester(b).pump();
    await b.assertClean('timer');
    expect(b.groupOf('Alpha todo'), 'progress');
    await tester(b).pump(const Duration(seconds: 2));
    await b.assertClean('timer after drop');
  }, tasks: () => demoTasks(timer: DateTime.now().toUtc().subtract(const Duration(minutes: 3)).toIso8601String()));

  scenario('Esc during a drag', (b, _) async {
    await b.press('Alpha todo');
    b.mouseAt = b.center('Beta todo') - const Offset(0, 123);
    await b.glide(b.center('Delta doing'));
    await tester(b).sendKeyEvent(LogicalKeyboardKey.escape);
    await tester(b).pump(const Duration(milliseconds: 16));
    await b.mouse.up();
    await tester(b).pump();
    await b.assertClean('esc');
  });

  scenario('open task detail right after a drop', (b, _) async {
    await b.drag('Alpha todo', b.center('Delta doing'));
    await b.hover(b.center('Beta todo'));
    await b.mouse.down(b.center('Beta todo'));
    await b.mouse.up();
    await tester(b).pumpAndSettle();
    expect(find.text('About Beta todo'), findsOneWidget);
    expect(b.errors, isEmpty);
  });

  scenario('a plain click opens detail, a drag opens no modal', (b, _) async {
    await b.drag('Alpha todo', b.center('Delta doing'));
    await b.assertClean('drag');
    await b.hover(b.center('Gamma todo'));
    await b.mouse.down(b.center('Gamma todo'));
    await b.mouse.up();
    await tester(b).pumpAndSettle();
    expect(find.byType(TaskDetail), findsOneWidget);
    expect(find.text('About Gamma todo'), findsOneWidget);
    expect(find.byType(PortBoard), findsOneWidget);
    expect(b.errors, isEmpty);
    expect(tester(b).takeException(), isNull);
  });
}

WidgetTester tester(Board board) => board.tester;
