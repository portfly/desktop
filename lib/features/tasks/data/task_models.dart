import 'dart:math';

import '../../../core/network/json.dart';

T parseEnum<T extends Enum>(List<T> values, String? raw, T fallback) {
  for (final v in values) {
    if (v.name == raw) return v;
  }
  return fallback;
}

enum TaskGroup {
  todo,
  progress,
  review,
  done;

  static TaskGroup parse(String? raw) => parseEnum(values, raw, todo);

  /// Ijrochi vazifani shu ustunlarga suradi; Done qilish va Review/Done'dan qaytarish egasi yoki admin ishi.
  static const assignee = [todo, progress, review];

  static List<TaskGroup> targets({required bool manage}) => manage ? values : assignee;
}

enum TaskPriority {
  high,
  medium,
  low;

  static TaskPriority parse(String? raw) => parseEnum(values, raw, medium);
}

enum TaskLevel {
  easy(1),
  normal(2),
  hard(3);

  const TaskLevel(this.weight);

  final int weight;

  static TaskLevel parse(String? raw) => parseEnum(values, raw, normal);
}

enum TaskType {
  story,
  task,
  bug;

  static TaskType parse(String? raw) => parseEnum(values, raw, task);
}

class Person {
  const Person({required this.id, required this.username, required this.fullName, this.photo});

  factory Person.fromJson(Json json) =>
      Person(id: json.integer('id'), username: json.string('username'), fullName: json.string('full_name'), photo: json.stringOrNull('photo'));

  final int id;
  final String username;
  final String fullName;
  final String? photo;

  String get name => fullName.isEmpty ? username : fullName;
}

class TeamMember {
  const TeamMember({required this.user, required this.title, required this.role});

  factory TeamMember.fromJson(Json json) =>
      TeamMember(user: Person.fromJson(json.object('user') ?? const {}), title: json.string('title'), role: json.string('role'));

  final Person user;
  final String title;
  final String role;

  bool get isOwner => role == 'owner';
}

class PortRef {
  const PortRef({
    required this.id,
    required this.uid,
    required this.name,
    required this.desc,
    required this.status,
    required this.role,
    required this.isAdmin,
    required this.team,
    this.owner,
    this.deadline,
  });

  factory PortRef.fromJson(Json json) => PortRef(
    id: json.integer('id'),
    uid: json.string('uid'),
    name: json.string('name'),
    desc: json.string('desc'),
    status: json.string('status'),
    role: json.stringOrNull('role'),
    isAdmin: json.flag('is_admin'),
    deadline: json.stringOrNull('deadline'),
    owner: json.object('owner') == null ? null : Person.fromJson(json.object('owner')!),
    team: json.objects('team').map(TeamMember.fromJson).toList(),
  );

  final int id;
  final String uid;
  final String name;
  final String desc;
  final String status;
  final String? role;
  final bool isAdmin;
  final String? deadline;
  final Person? owner;
  final List<TeamMember> team;

  bool get closed => status == 'done';
  bool get manage => role == 'owner' || isAdmin;
  bool get isMember => role == 'owner' || role == 'accepted';

  PortRef asClosed() =>
      PortRef(id: id, uid: uid, name: name, desc: desc, status: 'done', role: role, isAdmin: isAdmin, team: team, owner: owner, deadline: deadline);

  TeamMember? member(int userId) {
    for (final m in team) {
      if (m.user.id == userId) return m;
    }
    return null;
  }
}

class TaskImage {
  const TaskImage({required this.id, required this.url});

  factory TaskImage.fromJson(Json json) => TaskImage(id: json.integer('id'), url: json.string('url'));

  final int id;
  final String url;
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.portId,
    required this.portUid,
    required this.key,
    required this.title,
    required this.desc,
    required this.type,
    required this.group,
    required this.priority,
    required this.level,
    required this.backlog,
    required this.order,
    required this.assignees,
    required this.timeSpent,
    required this.syncedAt,
    this.images = const [],
    this.timerStartedAt,
    this.updatedAt,
  });

  factory TaskItem.fromJson(Json json, {DateTime? now}) => TaskItem(
    id: json.integer('id'),
    portId: json.integer('port'),
    portUid: json.string('port_uid'),
    key: json.string('key'),
    title: json.string('title'),
    desc: json.string('desc'),
    type: TaskType.parse(json.stringOrNull('type')),
    group: TaskGroup.parse(json.stringOrNull('group')),
    priority: TaskPriority.parse(json.stringOrNull('priority')),
    level: TaskLevel.parse(json.stringOrNull('level')),
    backlog: json.string('status') == 'backlog',
    order: json.integer('order'),
    assignees: json.objects('assignees').map(Person.fromJson).toList(),
    images: json.objects('images').map(TaskImage.fromJson).toList(),
    timeSpent: json.integer('time_spent'),
    timerStartedAt: json.date('timer_started_at'),
    updatedAt: json.date('updated_at'),
    syncedAt: now ?? DateTime.now(),
  );

  final int id;
  final int portId;
  final String portUid;
  final String key;
  final String title;
  final String desc;
  final TaskType type;
  final TaskGroup group;
  final TaskPriority priority;
  final TaskLevel level;
  final bool backlog;
  final int order;
  final List<Person> assignees;
  final List<TaskImage> images;
  final int timeSpent;
  final DateTime? timerStartedAt;
  final DateTime? updatedAt;
  final DateTime syncedAt;

  bool get running => timerStartedAt != null;
  bool get done => group == TaskGroup.done;
  bool get trackable => !backlog && (group == TaskGroup.todo || group == TaskGroup.progress);

  bool isAssignedTo(int userId) => assignees.any((a) => a.id == userId);

  bool movableBy(int userId, {required bool manage}) => manage || (isAssignedTo(userId) && group != TaskGroup.review && group != TaskGroup.done);

  int liveSpent(DateTime now) => timeSpent + (running ? max(0, now.difference(syncedAt).inSeconds) : 0);

  int liveSession(DateTime now) => running ? max(0, now.difference(timerStartedAt!).inSeconds) : 0;

  TaskItem withGroup(TaskGroup value) => _copy(group: value);

  TaskItem withBacklog(bool value) => _copy(backlog: value);

  TaskItem withOrder(int value) => _copy(order: value);

  TaskItem withImages(List<TaskImage> value) => _copy(images: value);

  TaskItem paused(DateTime now) => TaskItem(
    id: id,
    portId: portId,
    portUid: portUid,
    key: key,
    title: title,
    desc: desc,
    type: type,
    group: group,
    priority: priority,
    level: level,
    backlog: backlog,
    order: order,
    assignees: assignees,
    images: images,
    timeSpent: liveSpent(now),
    timerStartedAt: null,
    updatedAt: updatedAt,
    syncedAt: now,
  );

  TaskItem _copy({TaskGroup? group, bool? backlog, int? order, List<TaskImage>? images}) => TaskItem(
    id: id,
    portId: portId,
    portUid: portUid,
    key: key,
    title: title,
    desc: desc,
    type: type,
    group: group ?? this.group,
    priority: priority,
    level: level,
    backlog: backlog ?? this.backlog,
    order: order ?? this.order,
    assignees: assignees,
    images: images ?? this.images,
    timeSpent: timeSpent,
    timerStartedAt: timerStartedAt,
    updatedAt: updatedAt,
    syncedAt: syncedAt,
  );
}

class TimerEntry {
  const TimerEntry({
    required this.id,
    required this.taskId,
    required this.user,
    required this.startedAt,
    required this.seconds,
    required this.isRunning,
    this.endedAt,
    this.taskKey = '',
    this.taskTitle = '',
    this.portUid = '',
    this.portName = '',
  });

  factory TimerEntry.fromJson(Json json) => TimerEntry(
    id: json.integer('id'),
    taskId: json.integer('task'),
    user: Person.fromJson(json.object('user') ?? const {}),
    startedAt: json.date('started_at') ?? DateTime.now(),
    endedAt: json.date('ended_at'),
    seconds: json.integer('seconds'),
    isRunning: json.flag('is_running'),
    taskKey: json.string('task_key'),
    taskTitle: json.string('task_title'),
    portUid: json.string('port_uid'),
    portName: json.string('port_name'),
  );

  final int id;
  final int taskId;
  final Person user;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int seconds;
  final bool isRunning;
  final String taskKey;
  final String taskTitle;
  final String portUid;
  final String portName;

  int liveSeconds(DateTime now) => isRunning ? max(0, now.difference(startedAt).inSeconds) : seconds;
}

class UserTotal {
  const UserTotal({required this.user, required this.seconds, required this.entries, required this.running});

  factory UserTotal.fromJson(Json json) => UserTotal(
    user: Person.fromJson(json.object('user') ?? const {}),
    seconds: json.integer('seconds'),
    entries: json.integer('entries'),
    running: json.flag('running'),
  );

  final Person user;
  final int seconds;
  final int entries;
  final bool running;
}

class TaskTotal {
  const TaskTotal({required this.id, required this.key, required this.title, required this.group, required this.seconds});

  factory TaskTotal.fromJson(Json json) {
    final task = json.object('task') ?? const {};
    return TaskTotal(
      id: task.integer('id'),
      key: task.string('key'),
      title: task.string('title'),
      group: TaskGroup.parse(task.stringOrNull('group')),
      seconds: json.integer('seconds'),
    );
  }

  final int id;
  final String key;
  final String title;
  final TaskGroup group;
  final int seconds;
}

class TimerSummary {
  const TimerSummary({required this.total, required this.running, required this.users, required this.tasks, required this.fetchedAt});

  factory TimerSummary.fromJson(Json json, {DateTime? now}) => TimerSummary(
    total: json.integer('total'),
    running: json.objects('running').map(TimerEntry.fromJson).toList(),
    users: json.objects('users').map(UserTotal.fromJson).toList(),
    tasks: json.objects('tasks').map(TaskTotal.fromJson).toList(),
    fetchedAt: now ?? DateTime.now(),
  );

  final int total;
  final List<TimerEntry> running;
  final List<UserTotal> users;
  final List<TaskTotal> tasks;
  final DateTime fetchedAt;
}

class TimerLog {
  const TimerLog({required this.items, required this.hasMore, required this.fetchedAt});

  final List<TimerEntry> items;
  final bool hasMore;
  final DateTime fetchedAt;
}
