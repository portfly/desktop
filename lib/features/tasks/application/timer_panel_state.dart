import 'dart:math';

import '../../../core/network/json.dart';
import '../data/task_models.dart';

const timerPanelArgument = '--mini-panel';

class PanelTask {
  const PanelTask({
    required this.id,
    required this.key,
    required this.title,
    required this.port,
    required this.portUid,
    required this.spent,
    this.running = false,
  });

  factory PanelTask.of(TaskItem task, String port) =>
      PanelTask(id: task.id, key: task.key, title: task.title, port: port, portUid: task.portUid, spent: task.timeSpent, running: task.running);

  factory PanelTask.ofEntry(TimerEntry entry) =>
      PanelTask(id: entry.taskId, key: entry.taskKey, title: entry.taskTitle, port: entry.portName, portUid: entry.portUid, spent: 0, running: entry.isRunning);

  factory PanelTask.fromJson(Json json) => PanelTask(
    id: json.integer('id'),
    key: json.string('key'),
    title: json.string('title'),
    port: json.string('port'),
    portUid: json.string('port_uid'),
    spent: json.integer('spent'),
    running: json.flag('running'),
  );

  final int id;
  final String key;
  final String title;
  final String port;
  final String portUid;
  final int spent;
  final bool running;

  Json toJson() => {'id': id, 'key': key, 'title': title, 'port': port, 'port_uid': portUid, 'spent': spent, 'running': running};
}

/// Panelchaga yuboriladigan holat: [startedAt] bo'lsa timer yuryapti, bo'lmasa [current] pauzada.
class TimerPanelState {
  const TimerPanelState({
    required this.dark,
    required this.locale,
    required this.tasks,
    required this.sentAt,
    this.current,
    this.startedAt,
    this.pausedSeconds = 0,
    this.busy,
    this.error,
  });

  factory TimerPanelState.fromJson(Json json) {
    final current = json.object('current');
    return TimerPanelState(
      dark: json.flag('dark'),
      locale: json.string('locale'),
      current: current == null ? null : PanelTask.fromJson(current),
      startedAt: json.date('started_at'),
      pausedSeconds: json.integer('paused_seconds'),
      tasks: [for (final t in json.objects('tasks')) PanelTask.fromJson(t)],
      sentAt: json.date('sent_at') ?? DateTime.now(),
      busy: json.integerOrNull('busy'),
      error: json.stringOrNull('error'),
    );
  }

  final bool dark;
  final String locale;
  final PanelTask? current;
  final DateTime? startedAt;
  final int pausedSeconds;
  final List<PanelTask> tasks;
  final DateTime sentAt;
  final int? busy;
  final String? error;

  bool get running => startedAt != null;

  int seconds(DateTime now) {
    final started = startedAt;
    return started == null ? pausedSeconds : max(0, now.difference(started).inSeconds);
  }

  int spent(PanelTask task, DateTime now) => task.spent + (task.running && running ? max(0, now.difference(sentAt).inSeconds) : 0);

  Json toJson() => {
    'dark': dark,
    'locale': locale,
    'current': current?.toJson(),
    'started_at': startedAt?.toUtc().toIso8601String(),
    'paused_seconds': pausedSeconds,
    'tasks': [for (final t in tasks) t.toJson()],
    'sent_at': sentAt.toUtc().toIso8601String(),
    'busy': busy,
    'error': error,
  };
}
