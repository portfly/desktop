import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'popup_painter.dart';
import 'system_notifier.dart';

const popupChannel = MethodChannel('portfly/popup');

/// Burchakda chiqadigan o'z oynachamiz. Rasmini Flutter chizadi, oynani windows/runner/toast_popup.cpp va macos/Runner/ToastPopup.swift ko'rsatadi.
class PopupNotifier implements SystemNotifier {
  PopupNotifier({required this.style});

  final PopupStyle Function() style;
  final _latest = <int, int>{};
  int _ticket = 0;

  @override
  Future<void> start(NotificationTap onTap) async {
    popupChannel.setMethodCallHandler((call) async {
      if (call.method == 'tap') onTap(call.arguments as String, null);
    });
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload, NoteFace? face}) => _run(() async {
    final ticket = _latest[id] = ++_ticket;
    final scale = await popupChannel.invokeMethod<double>('scale') ?? 1;
    final image = await paintPopup(title: title, body: body, face: face, style: style(), scale: scale);
    if (_latest[id] != ticket) return;
    _latest.remove(id);
    await popupChannel.invokeMethod<void>('show', {
      'id': id,
      'width': image.width,
      'height': image.height,
      'card': _box(image.card),
      'close': _box(image.close),
      'pixels': image.pixels,
      'payload': payload,
    });
  });

  Int32List _box(Rect rect) => Int32List.fromList([rect.left.round(), rect.top.round(), rect.right.round(), rect.bottom.round()]);

  @override
  Future<void> cancel(int id) {
    _latest.remove(id);
    return _run(() => popupChannel.invokeMethod<void>('cancel', id));
  }

  @override
  Future<void> cancelAll() {
    _latest.clear();
    return _run(() => popupChannel.invokeMethod<void>('cancelAll'));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('PopupNotifier: $e');
    }
  }

  @override
  Future<void> dispose() async => popupChannel.setMethodCallHandler(null);
}
