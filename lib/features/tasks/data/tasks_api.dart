import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import 'task_models.dart';

class TaskDraft {
  const TaskDraft({
    required this.portId,
    required this.title,
    required this.desc,
    required this.type,
    required this.priority,
    required this.level,
    required this.assigneeIds,
    required this.backlog,
  });

  final int portId;
  final String title;
  final String desc;
  final TaskType type;
  final TaskPriority priority;
  final TaskLevel level;
  final List<int> assigneeIds;
  final bool backlog;

  Json get body => {
    'title': title,
    'desc': desc,
    'type': type.name,
    'priority': priority.name,
    'level': level.name,
    'status': backlog ? 'backlog' : 'task',
    'assignee_ids': assigneeIds,
  };
}

class TasksApi {
  const TasksApi(this._api);

  final ApiClient _api;

  Future<List<T>> _all<T>(String path, Map<String, Object?> query, T Function(Json) parse) async {
    final items = <T>[];
    for (var page = 1; page <= 50; page++) {
      final res = await _api.get<Json>(path, query: {...query, 'page': page, 'page_size': 100});
      items.addAll(res.objects('results').map(parse));
      if (res['next'] == null) break;
    }
    return items;
  }

  Future<List<PortRef>> teamPorts() => _all('/ports/', {'role': 'team'}, PortRef.fromJson);

  Future<PortRef> port(String uid) async => PortRef.fromJson(await _api.get<Json>('/ports/$uid/'));

  Future<List<TaskItem>> tasks({int? port, String? status, int? assignee}) {
    final now = DateTime.now();
    return _all('/ports/tasks/', {'port': port, 'status': status, 'assignee': assignee}, (j) => TaskItem.fromJson(j, now: now));
  }

  Future<TaskItem> task(int id) async => TaskItem.fromJson(await _api.get<Json>('/ports/tasks/$id/'));

  Future<TaskItem> create(TaskDraft draft) async => TaskItem.fromJson(await _api.post<Json>('/ports/tasks/', {'port': draft.portId, ...draft.body}));

  Future<TaskItem> update(int id, Json body) async => TaskItem.fromJson(await _api.patch<Json>('/ports/tasks/$id/', body));

  Future<TaskItem> move(int id, TaskGroup group) => update(id, {'group': group.name});

  Future<Map<int, int>> sortByPriority(int portId, TaskGroup group) async {
    final rows = await _api.post<List<Object?>>('/ports/tasks/sort-by-priority/', {'port': portId, 'group': group.name});
    return {
      for (final row in rows)
        if (row case {'id': final int id, 'order': final int order}) id: order,
    };
  }

  Future<TaskItem> setBacklog(int id, bool backlog) => update(id, {'status': backlog ? 'backlog' : 'task'});

  Future<void> delete(int id) => _api.delete<Object?>('/ports/tasks/$id/');

  Future<TaskImage> addImage(int id, String path) async => TaskImage.fromJson(await _api.upload<Json>('/ports/tasks/$id/images/', files: {'image': path}));

  Future<void> deleteImage(int id, int imageId) => _api.delete<Object?>('/ports/tasks/$id/images/$imageId/');

  Future<TaskItem> startTimer(int id) async => TaskItem.fromJson(await _api.post<Json>('/ports/tasks/$id/timer/start/'));

  Future<TaskItem> pauseTimer(int id) async => TaskItem.fromJson(await _api.post<Json>('/ports/tasks/$id/timer/pause/'));

  Future<List<TimerEntry>> taskTimers(int id) async {
    final res = await _api.get<List<Object?>>('/ports/tasks/$id/timers/');
    return [for (final e in res) TimerEntry.fromJson((e! as Map).cast<String, Object?>())];
  }

  Future<List<TimerEntry>> runningTimers() async {
    final res = await _api.get<Json>('/ports/timers/', query: {'running': 1, 'page_size': 50});
    return res.objects('results').map(TimerEntry.fromJson).toList();
  }

  Future<TimerSummary> timerSummary({required int portId, DateTime? since, int? userId}) async =>
      TimerSummary.fromJson(await _api.get<Json>('/ports/timers/summary/', query: {'port': portId, 'since': since?.toUtc().toIso8601String(), 'user': userId}));

  Future<TimerLog> timerEntries({required int portId, DateTime? since, int? userId, int page = 1}) async {
    final res = await _api.get<Json>(
      '/ports/timers/',
      query: {'port': portId, 'since': since?.toUtc().toIso8601String(), 'user': userId, 'page': page, 'page_size': 25},
    );
    return TimerLog(items: res.objects('results').map(TimerEntry.fromJson).toList(), hasMore: res['next'] != null, fetchedAt: DateTime.now());
  }
}
