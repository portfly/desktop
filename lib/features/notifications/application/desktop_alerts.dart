import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../../app/app_services.dart';
import '../../../core/network/live_client.dart';
import '../../../core/platform/system_notifier.dart';
import '../../../l10n/l10n.dart';
import '../../messages/data/messages_api.dart';
import '../../tasks/data/task_models.dart';
import '../data/notifications_api.dart';
import 'notification_routes.dart';

const _bodyLimit = 200;
const _keepsRunningId = 1;

/// Bildirishnoma va port chati idlari bitta ro'yxatda to'qnashmasin.
int _noteId(int id) => id * 2 + 2;

int _chatId(int portId) => portId * 2 + 3;

/// Yangi bildirishnoma va chat xabarlarini tizim xabarnomasi qilib ko'rsatadi. Ko'z oldida ochiq turgan chat jim turadi.
class DesktopAlerts {
  DesktopAlerts({required this.services, required this.notifier, required this.onOpen, bool Function()? focused}) : _focused = focused ?? _appFocused;

  final AppServices services;
  final SystemNotifier notifier;
  final void Function(String? route, String? token) onOpen;
  final bool Function() _focused;
  late final _notifications = NotificationsApi(services.api);
  late final _messages = MessagesApi(services.api);
  final _ports = <int, PortRef>{};
  StreamSubscription<LiveEvent>? _live;
  AppLifecycleListener? _lifecycle;

  static bool _appFocused() => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  AppLocalizations get _l10n => lookupAppLocalizations(services.settings.locale);

  Future<void> start() async {
    _live = services.live.of({'notification', 'message', 'read'}).listen(_onEvent);
    _lifecycle = AppLifecycleListener(onResume: notifier.cancelAll);
    await notifier.start(_onTap);
  }

  bool get _quiet => !services.settings.systemNotifications || !services.auth.isSignedIn;

  PortRef? get _chatInView => _focused() ? services.openChat : null;

  Future<void> _onEvent(LiveEvent event) async {
    if (event.type == 'read') {
      final port = event.port;
      if (port != null) await notifier.cancel(_chatId(port));
      return;
    }
    if (_quiet) return;
    try {
      await (event.type == 'message' ? _showMessage(event) : _showNotification(event));
    } catch (e) {
      debugPrint('DesktopAlerts: $e');
    }
  }

  Future<void> _showNotification(LiveEvent event) async {
    final page = await _notifications.page(unreadOnly: true, size: 10);
    final note = page.items.where((n) => n.id == event.id).firstOrNull;
    if (note == null || _quiet) return;
    final route = routeForNotificationUrl(note.url);
    final chat = _chatInView;
    if (chat != null && route == chatRoute(chat.uid)) return;
    await _show(id: _noteId(note.id), title: note.title, body: note.body, route: route, note: note.id, face: _face(note.actor?.name, note.actor?.photo));
  }

  Future<void> _showMessage(LiveEvent event) async {
    final me = services.auth.account?.id;
    final id = event.id;
    if (event.action != 'created' || me == null || id == null) return;
    final message = await _messages.message(id);
    final author = message.user;
    if (message.isEvent || message.isDeleted || author == null || message.isMine(me) || message.users.any((u) => u.id == me)) return;
    final port = await _port(message.portId);
    if (port == null || _quiet || _chatInView?.id == port.id) return;
    await _show(
      id: _chatId(port.id),
      title: '${author.name} · ${port.name}',
      body: message.content.isNotEmpty ? message.content : _l10n.chatPhoto,
      route: chatRoute(port.uid),
      face: _face(author.name, author.photo),
    );
  }

  NoteFace? _face(String? name, String? photo) => name == null || name.isEmpty ? null : (name: name, photo: photo);

  Future<PortRef?> _port(int id) async {
    if (!_ports.containsKey(id)) {
      _ports
        ..clear()
        ..addAll({for (final p in await _messages.tasks.teamPorts()) p.id: p});
    }
    return _ports[id];
  }

  Future<void> showKeepsRunning() async {
    if (!services.settings.systemNotifications) return;
    await _show(id: _keepsRunningId, title: _l10n.desktopStillRunning, body: _l10n.desktopStillRunningHint);
  }

  Future<void> _show({required int id, required String title, required String body, String? route, int? note, NoteFace? face}) => notifier.show(
    id: id,
    title: title,
    body: body.length > _bodyLimit ? '${body.characters.take(_bodyLimit)}…' : body,
    payload: jsonEncode({'route': ?route, 'note': ?note}),
    face: face,
  );

  void _onTap(String payload, String? token) {
    Map<String, Object?> data = const {};
    try {
      data = jsonDecode(payload) as Map<String, Object?>;
    } catch (_) {}
    final note = data['note'] as int?;
    if (note != null) unawaited(_markRead(note));
    onOpen(data['route'] as String?, token);
  }

  Future<void> _markRead(int id) async {
    try {
      await _notifications.markRead(id);
      await services.refreshUnreadNotifications();
    } catch (e) {
      debugPrint('DesktopAlerts: $e');
    }
  }

  Future<void> dispose() async {
    _lifecycle?.dispose();
    await _live?.cancel();
    await notifier.dispose();
  }
}
