import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import 'notification_models.dart';

class NotificationsApi {
  const NotificationsApi(this._api);

  final ApiClient _api;

  Future<Page<AppNotification>> page({bool unreadOnly = false, int? before, int size = 30}) async {
    final json = await _api.get<Json>('/notifications/', query: {'page_size': size, if (unreadOnly) 'unread': 'true', 'before': before});
    return Page.fromJson(json, AppNotification.fromJson);
  }

  Future<int> unreadCount() async => (await _api.get<Json>('/notifications/unread-count/')).integer('unread');

  Future<void> markRead(int id) => _api.post<Object?>('/notifications/$id/read/');

  Future<void> markAllRead() => _api.post<Object?>('/notifications/read-all/');
}
