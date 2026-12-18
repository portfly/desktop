import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../../tasks/data/task_models.dart';
import '../../tasks/data/tasks_api.dart';
import 'message_models.dart';

class MessagesApi {
  MessagesApi(this._api) : tasks = TasksApi(_api);

  final ApiClient _api;
  final TasksApi tasks;

  static const pageSize = 50;

  Future<List<ChatThread>> threads() async {
    final results = await Future.wait([tasks.teamPorts(), recent()]);
    final ports = results[0] as List<PortRef>;
    final last = results[1] as Map<int, Message>;
    return [for (final p in ports) ChatThread(port: p, last: last[p.id])];
  }

  Future<Map<int, Message>> recent() async {
    final res = await _api.get<Json>('/ports/messages/', query: {'ordering': '-created_at', 'page_size': 100});
    final last = <int, Message>{};
    for (final m in res.objects('results').map(Message.fromJson)) {
      last.putIfAbsent(m.portId, () => m);
    }
    return last;
  }

  Future<MessagePage> page(int portId, int page) async {
    final res = await _api.get<Json>('/ports/messages/', query: {'port': portId, 'ordering': '-created_at', 'page': page, 'page_size': pageSize});
    return MessagePage(items: res.objects('results').map(Message.fromJson).toList(), hasMore: res['next'] != null);
  }

  Future<Message> message(int id) async => Message.fromJson(await _api.get<Json>('/ports/messages/$id/'));

  Future<Message> send(int portId, String content, {String? imagePath, int? replyTo}) async {
    if (imagePath != null) {
      return Message.fromJson(
        await _api.upload<Json>(
          '/ports/messages/',
          fields: {'port': '$portId', 'content': content, 'reply_to': ?replyTo?.toString()},
          files: {'image': imagePath},
        ),
      );
    }
    return Message.fromJson(await _api.post<Json>('/ports/messages/', {'port': portId, 'content': content, 'reply_to': ?replyTo}));
  }

  Future<Message> edit(int id, String content) async => Message.fromJson(await _api.patch<Json>('/ports/messages/$id/', {'content': content}));

  Future<void> delete(int id) => _api.delete<Object?>('/ports/messages/$id/');

  Future<Map<int, int>> unread() async => parseUnread(await _api.get<Json>('/ports/messages/unread/'));

  Future<Map<int, int>> markRead(int portId) async => parseUnread(await _api.post<Json>('/ports/messages/read/', {'port': portId}));

  static Map<int, int> parseUnread(Json json) {
    final ports = json.object('ports') ?? const {};
    return {
      for (final e in ports.entries)
        if (int.tryParse(e.key) != null) int.parse(e.key): (e.value as num?)?.toInt() ?? 0,
    };
  }

  Future<List<MentionSource>> mentionSources(int portId) async {
    final sources = <MentionSource>[];
    try {
      final items = await tasks.tasks(port: portId);
      sources.addAll([for (final t in items) MentionSource(key: t.key, label: t.title, isTask: true)]);
    } catch (_) {
      return sources;
    }
    try {
      for (var page = 1; page <= 10; page++) {
        final res = await _api.get<Json>('/ports/documents/', query: {'port': portId, 'page': page, 'page_size': 100});
        sources.addAll([
          for (final d in res.objects('results')) MentionSource(key: d.string('key'), label: d.string('name'), isTask: false, kind: d.string('kind')),
        ]);
        if (res['next'] == null) break;
      }
    } catch (_) {
      return sources;
    }
    return sources;
  }

  Future<TaskItem> task(int id) => tasks.task(id);
}
