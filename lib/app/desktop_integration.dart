import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Bidi;

import '../core/platform/mini_window.dart';
import '../core/platform/system_notifier.dart';
import '../core/platform/system_tray.dart';
import '../core/theme/app_colors.dart';
import '../features/notifications/application/desktop_alerts.dart';
import '../features/notifications/application/notification_routes.dart';
import '../features/tasks/application/timer_panel.dart';
import '../l10n/l10n.dart';
import 'app_services.dart';
import 'app_settings.dart';

const _hintKey = 'portfly.tray.hint';
const _trayWait = Duration(seconds: 15);

PopupStyle _popupStyle(AppSettings settings) {
  final rtl = Bidi.isRtlLanguage(settings.locale.languageCode);
  return (colors: settings.dark ? AppColors.dark : AppColors.light, direction: rtl ? TextDirection.rtl : TextDirection.ltr);
}

/// Kompyuter bilan bog'lanish: soat yonidagi belgi, X bosilganda fonda qolish va tizim xabarnomalari.
class DesktopIntegration {
  DesktopIntegration(this._services, {SystemTray? tray, SystemNotifier? notifier, MiniWindow? miniWindow})
    : tray = tray ?? SystemTray.forPlatform(),
      _miniWindow = miniWindow ?? MiniWindow(),
      _notifier = notifier ?? SystemNotifier.forPlatform(style: () => _popupStyle(_services.settings));

  final AppServices _services;
  final SystemTray tray;
  final SystemNotifier _notifier;
  final MiniWindow _miniWindow;
  late final _timerPanel = TimerPanel(services: _services, window: _miniWindow, onOpen: (route) => _open(route, null));
  late final _alerts = DesktopAlerts(services: _services, notifier: _notifier, onOpen: _open);
  GoRouter? _router;
  Timer? _trayTimer;

  Future<void> start(GoRouter router, {bool hidden = false}) async {
    _router = router;
    _services.window.onCloseRequest = _onClose;
    for (final source in [_services.unreadNotifications, _services.unreadMessages, _services.settings]) {
      source.addListener(_updateTray);
    }
    await tray.start(
      onOpen: (token) => _services.window.show(token: token),
      onQuit: quit,
    );
    await _updateTray();
    if (hidden) {
      _trayTimer = Timer(_trayWait, () {
        if (!tray.available.value) _services.window.show();
      });
    }
    await _alerts.start();
    _timerPanel.start();
  }

  Future<void> _updateTray() {
    final l10n = lookupAppLocalizations(_services.settings.locale);
    return tray.update(unread: _services.unreadNotifications.value + _services.unreadMessages.value > 0, labels: (open: l10n.trayOpen, quit: l10n.trayQuit));
  }

  Future<void> _onClose() async {
    if (!_services.settings.keepInTray || !tray.available.value) return quit();
    await _services.window.hide();
    if (_services.storage.readString(_hintKey) != null) return;
    await _services.storage.writeString(_hintKey, 'shown');
    await _alerts.showKeepsRunning();
  }

  void _open(String? route, String? token) {
    _services.window.show(token: token);
    final router = _router;
    if (route == null || router == null || !_services.auth.isSignedIn) return;
    if (isShellTabRoute(route)) {
      router.go(route);
    } else if (router.state.uri.toString() != route) {
      router.push(route);
    }
  }

  Future<void> quit() async {
    _trayTimer?.cancel();
    try {
      await Future.wait([_notifier.cancelAll(), tray.dispose(), _timerPanel.dispose()]).timeout(const Duration(seconds: 2));
    } catch (e) {
      debugPrint('DesktopIntegration: $e');
    }
    await _services.window.quit();
  }
}
