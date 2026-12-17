import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart' as path;

import 'linux_notifier.dart';

typedef NotificationTap = void Function(String payload, String? token);

/// Ekrandagi tizim xabarnomasi. Bir xil [show] id qayta yuborilsa, avvalgisining o'rniga chiqadi.
abstract class SystemNotifier {
  factory SystemNotifier.forPlatform() => defaultTargetPlatform == TargetPlatform.linux ? LinuxNotifier() : _PluginNotifier();

  Future<void> start(NotificationTap onTap);

  Future<void> show({required int id, required String title, required String body, required String payload});

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<void> dispose();
}

String bundledAsset(String asset) => path.join(path.dirname(Platform.resolvedExecutable), 'data', 'flutter_assets', path.joinAll(asset.split('/')));

const _appUserModelId = 'me.portfly.app';
const _activationGuid = '8f6b1d2e-5c47-4a9b-9e0c-3d7a64f1b582';

class _PluginNotifier implements SystemNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  @override
  Future<void> start(NotificationTap onTap) async {
    try {
      final started = await _plugin.initialize(
        settings: InitializationSettings(
          macOS: const DarwinInitializationSettings(requestBadgePermission: false),
          windows: WindowsInitializationSettings(
            appName: 'Portfly',
            appUserModelId: _appUserModelId,
            guid: _activationGuid,
            iconPath: bundledAsset('assets/tray/tray.png'),
            groupName: 'portfly',
          ),
        ),
        onDidReceiveNotificationResponse: (response) => onTap(response.payload ?? '', null),
      );
      _ready = started ?? false;
    } catch (e) {
      debugPrint('SystemNotifier: $e');
    }
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) => _run(
    () => _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: const NotificationDetails(macOS: DarwinNotificationDetails(presentBadge: false), windows: WindowsNotificationDetails()),
    ),
  );

  @override
  Future<void> cancel(int id) => _run(() => _plugin.cancel(id: id));

  @override
  Future<void> cancelAll() => _run(_plugin.cancelAll);

  Future<void> _run(Future<void> Function() action) async {
    if (!_ready) return;
    try {
      await action();
    } catch (e) {
      debugPrint('SystemNotifier: $e');
    }
  }

  @override
  Future<void> dispose() async {}
}
