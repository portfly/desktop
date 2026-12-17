import '../data/task_models.dart';

enum MyTab { active, doing, done, all }

const statusOrder = [TaskGroup.progress, TaskGroup.review, TaskGroup.todo, TaskGroup.done];

class StatusGroup {
  const StatusGroup(this.group, this.tasks);

  final TaskGroup group;
  final List<TaskItem> tasks;
}

class TaskFilter {
  const TaskFilter({this.portId, this.highOnly = false});

  final int? portId;
  final bool highOnly;

  bool get active => portId != null || highOnly;

  TaskFilter copyWith({int? portId, bool clearPort = false, bool? highOnly}) =>
      TaskFilter(portId: clearPort ? null : (portId ?? this.portId), highOnly: highOnly ?? this.highOnly);
}

int compareByPriority(TaskItem a, TaskItem b) => a.priority.index - b.priority.index;

bool _inTab(TaskItem t, MyTab tab) => switch (tab) {
  MyTab.active => !t.done,
  MyTab.doing => t.group == TaskGroup.progress || t.group == TaskGroup.review,
  MyTab.done => t.done,
  MyTab.all => true,
};

int compareRunningFirst(TaskItem a, TaskItem b) {
  final running = (b.running ? 1 : 0) - (a.running ? 1 : 0);
  return running != 0 ? running : compareByPriority(a, b);
}

List<TaskItem> inTab(List<TaskItem> tasks, MyTab tab) => tasks.where((t) => _inTab(t, tab)).toList()..sort(compareRunningFirst);

int tabCount(List<TaskItem> tasks, MyTab tab) => tasks.where((t) => _inTab(t, tab)).length;

List<TaskItem> applyFilter(List<TaskItem> tasks, TaskFilter filter) => [
  for (final t in tasks)
    if ((filter.portId == null || t.portId == filter.portId) && (!filter.highOnly || t.priority == TaskPriority.high)) t,
];

List<StatusGroup> groupByStatus(List<TaskItem> tasks, MyTab tab) {
  if (tab == MyTab.done) return tasks.isEmpty ? const [] : [StatusGroup(TaskGroup.done, tasks)];
  return [
    for (final g in statusOrder)
      if (tasks.any((t) => t.group == g))
        StatusGroup(g, [
          for (final t in tasks)
            if (t.group == g) t,
        ]),
  ];
}

int effortOf(Iterable<TaskItem> tasks) => tasks.fold(0, (sum, t) => sum + t.level.weight);

int progressPercent(List<TaskItem> tasks) {
  final total = effortOf(tasks);
  return total == 0 ? 0 : (effortOf(tasks.where((t) => t.done)) * 100 / total).round();
}
