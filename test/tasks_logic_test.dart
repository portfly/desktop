import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/core/network/api_client.dart';
import 'package:portfly_app/features/tasks/application/task_dates.dart';
import 'package:portfly_app/features/tasks/application/task_filters.dart';
import 'package:portfly_app/features/tasks/application/task_time.dart';
import 'package:portfly_app/features/tasks/data/task_models.dart';
import 'package:portfly_app/features/tasks/data/tasks_api.dart';
import 'package:portfly_app/l10n/l10n.dart';

Map<String, Object?> taskJson(
  int id, {
  String group = 'todo',
  String status = 'task',
  String priority = 'medium',
  List<int> assignees = const [1],
  String? timer,
  int spent = 0,
}) => {
  'id': id,
  'port': 7,
  'port_uid': 'abcdefghijk',
  'key': 'T${id}X',
  'title': 'Task $id',
  'desc': '',
  'type': 'bug',
  'group': group,
  'priority': priority,
  'status': status,
  'level': 'hard',
  'order': id,
  'assignees': [
    for (final a in assignees) {'id': a, 'username': 'user$a', 'full_name': a == 1 ? 'Ada Lovelace' : '', 'photo': null, 'badges': <String>[]},
  ],
  'time_spent': spent,
  'timer_started_at': timer,
  'created_at': '2026-11-01T10:00:00Z',
  'updated_at': '2026-11-02T10:00:00Z',
};

http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('assignees cannot finish a task or take it back from review', () {
    TaskItem item(String group) => TaskItem.fromJson(taskJson(1, group: group));
    expect(TaskGroup.targets(manage: false), [TaskGroup.todo, TaskGroup.progress, TaskGroup.review]);
    expect(TaskGroup.targets(manage: true), TaskGroup.values);
    expect(item('progress').movableBy(1, manage: false), isTrue);
    expect(item('progress').movableBy(2, manage: false), isFalse);
    expect(item('review').movableBy(1, manage: false), isFalse);
    expect(item('done').movableBy(1, manage: false), isFalse);
    expect(item('done').movableBy(2, manage: true), isTrue);
  });

  group('models', () {
    test('task parses enums, assignees and timers', () {
      final now = DateTime(2026, 11, 4, 12);
      final task = TaskItem.fromJson(
        taskJson(3, group: 'progress', status: 'backlog', assignees: [1, 2], timer: '2026-11-04T11:00:00Z', spent: 120),
        now: now,
      );
      expect(task.group, TaskGroup.progress);
      expect(task.type, TaskType.bug);
      expect(task.level, TaskLevel.hard);
      expect(task.level.weight, 3);
      expect(task.backlog, isTrue);
      expect(task.running, isTrue);
      expect(task.assignees.map((a) => a.name), ['Ada Lovelace', 'user2']);
      expect(task.isAssignedTo(2), isTrue);
      expect(task.liveSpent(now.add(const Duration(seconds: 30))), 150);
    });

    test('unknown enum values fall back', () {
      final task = TaskItem.fromJson({...taskJson(1), 'group': 'weird', 'priority': null});
      expect(task.group, TaskGroup.todo);
      expect(task.priority, TaskPriority.medium);
    });

    test('pausing folds the live time into the total', () {
      final now = DateTime(2026, 11, 4, 12);
      final task = TaskItem.fromJson(taskJson(1, timer: '2026-11-04T11:00:00Z', spent: 60), now: now);
      final paused = task.paused(now.add(const Duration(seconds: 10)));
      expect(paused.running, isFalse);
      expect(paused.timeSpent, 70);
    });

    test('port decides manage and closed', () {
      final owner = PortRef.fromJson({'id': 7, 'uid': 'abc', 'name': 'P', 'status': 'track', 'role': 'owner', 'team': []});
      final admin = PortRef.fromJson({'id': 7, 'uid': 'abc', 'name': 'P', 'status': 'done', 'role': 'accepted', 'is_admin': true, 'team': []});
      final member = PortRef.fromJson({'id': 7, 'uid': 'abc', 'name': 'P', 'status': 'track', 'role': 'accepted', 'team': []});
      expect(owner.manage, isTrue);
      expect(admin.manage, isTrue);
      expect(admin.closed, isTrue);
      expect(member.manage, isFalse);
      expect(member.isMember, isTrue);
    });

    test('timer summary parses nested objects', () {
      final summary = TimerSummary.fromJson({
        'total': 90,
        'running': [
          {
            'id': 1,
            'task': 3,
            'user': {'id': 1, 'username': 'a', 'full_name': 'A'},
            'started_at': '2026-11-04T10:00:00Z',
            'ended_at': null,
            'seconds': 40,
            'is_running': true,
            'task_key': 'ABC',
            'task_title': 'Do',
          },
        ],
        'users': [
          {
            'user': {'id': 1, 'username': 'a'},
            'seconds': 90,
            'entries': 2,
            'running': true,
          },
        ],
        'tasks': [
          {
            'task': {'id': 3, 'key': 'ABC', 'title': 'Do', 'group': 'review'},
            'seconds': 90,
          },
        ],
      });
      expect(summary.running.single.isRunning, isTrue);
      expect(summary.running.single.taskKey, 'ABC');
      expect(summary.users.single.entries, 2);
      expect(summary.tasks.single.group, TaskGroup.review);
    });
  });

  test('spent time shows the three largest units, from seconds up to years', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(spentLabel(l10n, 0), '0s');
    expect(spentLabel(l10n, 40), '40s');
    expect(spentLabel(l10n, 3590), '59m 50s');
    expect(spentLabel(l10n, 328 * 60 + 12), '5h 28m 12s');
    expect(spentLabel(l10n, 7232 * 60 + 17), '5d 32m');
    expect(spentLabel(l10n, 45 * 86400 + 5 * 3600), '1mo 15d 5h');
    expect(spentLabel(l10n, 400 * 86400), '1y 1mo 5d');
  });

  group('dates', () {
    test('iso round trip and day difference', () {
      expect(isoOfDate(DateTime(2026, 3, 9)), '2026-03-09');
      expect(dateOfIso('2026-03-09T00:00:00Z'), DateTime(2026, 3, 9));
      expect(dateOfIso('nope'), isNull);
      expect(daysBetween(DateTime(2026, 11, 4), DateTime(2026, 11, 6)), 2);
      expect(daysBetween(DateTime(2026, 11, 4, 23), DateTime(2026, 11, 3)), -1);
    });

    test('period starts', () {
      final wed = DateTime(2026, 11, 4, 15, 30);
      expect(periodStart('today', wed), DateTime(2026, 11, 4));
      expect(periodStart('week', wed), DateTime(2026, 11, 2));
      expect(periodStart('month', wed), DateTime(2026, 11, 1));
    });
  });

  group('filters', () {
    TaskItem t(int id, {String group = 'todo', String priority = 'medium'}) => TaskItem.fromJson(taskJson(id, group: group, priority: priority));

    test('tabs and counts', () {
      final tasks = [t(1), t(2, group: 'progress', priority: 'low'), t(3, group: 'review', priority: 'high'), t(4, group: 'done')];
      expect(inTab(tasks, MyTab.active).map((e) => e.id), [3, 1, 2]);
      expect(tabCount(tasks, MyTab.doing), 2);
      expect(tabCount(tasks, MyTab.done), 1);
      expect(tabCount(tasks, MyTab.all), 4);
    });

    test('a running task comes first', () {
      final running = TaskItem.fromJson(taskJson(5, group: 'progress', priority: 'low', timer: '2026-12-07T10:00:00Z'));
      final tasks = [t(1, priority: 'high'), t(2, group: 'progress'), running];
      expect(inTab(tasks, MyTab.active).map((e) => e.id), [5, 1, 2]);
    });

    test('filters combine', () {
      final tasks = [t(1, priority: 'high'), t(2), t(3, priority: 'high')];
      expect(applyFilter(tasks, const TaskFilter(highOnly: true)).map((e) => e.id), [1, 3]);
      expect(applyFilter(tasks, const TaskFilter(portId: 99)), isEmpty);
      expect(const TaskFilter().active, isFalse);
    });

    test('groups by status in order', () {
      final tasks = [t(1), t(2, group: 'done'), t(3, group: 'review'), t(4, group: 'progress'), t(5)];
      final groups = groupByStatus(tasks, MyTab.all);
      expect(groups.map((g) => g.group), [TaskGroup.progress, TaskGroup.review, TaskGroup.todo, TaskGroup.done]);
      expect(groups.map((g) => g.tasks.map((e) => e.id).toList()), [
        [4],
        [3],
        [1, 5],
        [2],
      ]);
      expect(groupByStatus([t(2, group: 'done')], MyTab.done).single.group, TaskGroup.done);
    });

    test('progress percent', () {
      expect(progressPercent(const []), 0);
      expect(progressPercent([t(1, group: 'done'), t(2), t(3)]), 33);
    });
  });

  group('api', () {
    test('lists every page and sends the status filter', () async {
      final seen = <Uri>[];
      final api = TasksApi(
        ApiClient(
          baseUrl: 'http://x',
          client: MockClient((r) async {
            seen.add(r.url);
            final page = int.parse(r.url.queryParameters['page']!);
            return json({
              'count': 2,
              'next': page == 1 ? 'http://x/ports/tasks/?page=2' : null,
              'previous': null,
              'results': [taskJson(page)],
            });
          }),
        ),
      );
      final tasks = await api.tasks(port: 7, status: 'task');
      expect(tasks.map((e) => e.id), [1, 2]);
      expect(seen.first.path, '/ports/tasks/');
      expect(seen.first.queryParameters['port'], '7');
      expect(seen.first.queryParameters['status'], 'task');
      expect(seen.first.queryParameters['page_size'], '100');
    });

    test('create posts the draft body', () async {
      late Map<String, Object?> body;
      final api = TasksApi(
        ApiClient(
          baseUrl: 'http://x',
          client: MockClient((r) async {
            body = (jsonDecode(r.body) as Map).cast<String, Object?>();
            return json(taskJson(9), 201);
          }),
        ),
      );
      final task = await api.create(
        const TaskDraft(
          portId: 7,
          title: 'Ship',
          desc: 'now',
          type: TaskType.story,
          priority: TaskPriority.high,
          level: TaskLevel.easy,
          assigneeIds: [1, 2],
          backlog: true,
        ),
      );
      expect(task.id, 9);
      expect(body['port'], 7);
      expect(body['status'], 'backlog');
      expect(body['type'], 'story');
      expect(body['assignee_ids'], [1, 2]);
    });

    test('move patches the group and timers hit the timer routes', () async {
      final calls = <String>[];
      final api = TasksApi(
        ApiClient(
          baseUrl: 'http://x',
          client: MockClient((r) async {
            calls.add('${r.method} ${r.url.path} ${r.body}');
            return json(taskJson(4, group: 'progress'));
          }),
        ),
      );
      await api.move(4, TaskGroup.progress);
      await api.startTimer(4);
      await api.pauseTimer(4);
      expect(calls[0], 'PATCH /ports/tasks/4/ {"group":"progress"}');
      expect(calls[1], startsWith('POST /ports/tasks/4/timer/start/'));
      expect(calls[2], startsWith('POST /ports/tasks/4/timer/pause/'));
    });

    test('timer log reports whether more pages exist', () async {
      final api = TasksApi(
        ApiClient(
          baseUrl: 'http://x',
          client: MockClient((r) async {
            expect(r.url.queryParameters['since'], endsWith('Z'));
            expect(r.url.queryParameters['user'], '3');
            return json({'count': 30, 'next': 'http://x/ports/timers/?page=2', 'previous': null, 'results': <Object>[]});
          }),
        ),
      );
      final log = await api.timerEntries(portId: 7, since: DateTime(2026, 11, 2), userId: 3);
      expect(log.hasMore, isTrue);
      expect(log.items, isEmpty);
    });
  });
}
