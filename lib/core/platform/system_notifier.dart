import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as path;

import '../theme/app_colors.dart';
import 'linux_notifier.dart';
import 'popup_notifier.dart';

typedef NotificationTap = void Function(String payload, String? token);
typedef NoteFace = ({String name, String? photo});
typedef PopupStyle = ({AppColors colors, TextDirection direction});

/// Ekranga chiqadigan xabarnoma: Windows va macOS'da o'zimizning oynacha, Linux'da tizimniki (Wayland oynani burchakka qo'ydirmaydi).
/// Bir xil [show] id qayta yuborilsa, avvalgisining o'rniga chiqadi.
abstract class SystemNotifier {
  factory SystemNotifier.forPlatform({required PopupStyle Function() style}) =>
      defaultTargetPlatform == TargetPlatform.linux ? LinuxNotifier() : PopupNotifier(style: style);

  Future<void> start(NotificationTap onTap);

  Future<void> show({required int id, required String title, required String body, required String payload, NoteFace? face});

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<void> dispose();
}

String bundledAsset(String asset) => path.join(path.dirname(Platform.resolvedExecutable), 'data', 'flutter_assets', path.joinAll(asset.split('/')));
