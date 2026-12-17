import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart';

import 'system_notifier.dart';

const _appId = 'me.portfly.app';
const _service = 'org.freedesktop.Notifications';
const _defaultAction = 'default';
const _normalUrgency = 1;
const _systemTimeout = -1;
final _path = DBusObjectPath('/org/freedesktop/Notifications');

/// Linux'dagi tizim xabarnomalari, to'g'ridan-to'g'ri D-Bus orqali. Bosilganda oynani oldinga chiqarish belgisini
/// (`ActivationToken`) ham oladi — usiz Wayland oynani ko'tarmaydi.
class LinuxNotifier implements SystemNotifier {
  LinuxNotifier({DBusClient? client}) : _injected = client;

  final DBusClient? _injected;
  final _shown = <int, ({int system, String payload})>{};
  final _tokens = <int, String>{};
  final _signals = <StreamSubscription<DBusSignal>>[];
  DBusClient? _client;
  NotificationTap? _onTap;

  @override
  Future<void> start(NotificationTap onTap) async {
    _onTap = onTap;
    final client = _client = _injected ?? DBusClient.session();
    void follow(String name, void Function(int id, DBusSignal signal) handle) {
      final stream = DBusSignalStream(client, interface: _service, name: name, path: _path);
      _signals.add(stream.listen((s) => handle(s.values.first.asUint32(), s), onError: (Object e) => debugPrint('LinuxNotifier: $e')));
    }

    follow('ActivationToken', (id, s) => _tokens[id] = s.values[1].asString());
    follow('ActionInvoked', (id, _) => _invoked(id));
    follow('NotificationClosed', (id, _) {
      _tokens.remove(id);
      _shown.removeWhere((_, n) => n.system == id);
    });
  }

  void _invoked(int system) {
    final note = _shown.values.where((n) => n.system == system).firstOrNull;
    if (note != null) _onTap?.call(note.payload, _tokens.remove(system));
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload, NoteFace? face}) async {
    final reply = await _call('Notify', [
      const DBusString('Portfly'),
      DBusUint32(_shown[id]?.system ?? 0),
      DBusString(_icon),
      DBusString(title),
      DBusString(_escape(body)),
      DBusArray.string(const [_defaultAction, 'Portfly']),
      DBusDict.stringVariant(const {
        'desktop-entry': DBusString(_appId),
        'category': DBusString('im.received'),
        'sound-name': DBusString('message-new-instant'),
        'urgency': DBusByte(_normalUrgency),
      }),
      const DBusInt32(_systemTimeout),
    ]);
    if (reply != null) _shown[id] = (system: reply.values.single.asUint32(), payload: payload);
  }

  /// AppImage tizimga o'rnatilmagan, uning ikonkasini nomi bo'yicha topib bo'lmaydi.
  String get _icon => Platform.environment.containsKey('APPIMAGE') ? bundledAsset('assets/tray/tray.png') : _appId;

  String _escape(String text) => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  @override
  Future<void> cancel(int id) async {
    final note = _shown.remove(id);
    if (note != null) await _call('CloseNotification', [DBusUint32(note.system)]);
  }

  @override
  Future<void> cancelAll() => Future.wait([..._shown.keys].map(cancel));

  Future<DBusMethodSuccessResponse?> _call(String name, List<DBusValue> values) async {
    try {
      return await _client?.callMethod(destination: _service, path: _path, interface: _service, name: name, values: values);
    } catch (e) {
      debugPrint('LinuxNotifier: $e');
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    for (final signal in _signals) {
      await signal.cancel();
    }
    await _client?.close();
    _client = null;
  }
}
