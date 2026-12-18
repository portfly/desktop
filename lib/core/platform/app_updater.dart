import 'package:auto_updater/auto_updater.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

abstract final class AppUpdater {
  static const _interval = Duration(hours: 6);

  static bool get supported =>
      !kIsWeb && AppConfig.appcastUrl.isNotEmpty && (defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.macOS);

  static Future<void> init() async {
    if (!supported) return;
    try {
      await autoUpdater.setFeedURL(AppConfig.appcastUrl);
      await autoUpdater.setScheduledCheckInterval(_interval.inSeconds);
      await autoUpdater.checkForUpdates(inBackground: true);
    } catch (e) {
      debugPrint('AppUpdater: $e');
    }
  }

  /// Yangilanishni hozir tekshiradi va topilsa o'rnatish oynasini ko'rsatadi.
  static Future<bool> checkNow() async {
    if (!supported) return false;
    try {
      await autoUpdater.checkForUpdates(inBackground: false);
      return true;
    } catch (e) {
      debugPrint('AppUpdater: $e');
      return false;
    }
  }
}
