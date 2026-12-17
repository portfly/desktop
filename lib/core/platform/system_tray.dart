import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';

import 'linux_tray.dart';

typedef TrayLabels = ({String open, String quit});

/// Soat yonidagi belgi: bosilsa oyna ochiladi, menyusida "ochish" va "chiqish" bor, o'qilmagan narsa bo'lsa nuqta chiqadi.
abstract class SystemTray {
  factory SystemTray.forPlatform() => defaultTargetPlatform == TargetPlatform.linux ? LinuxTray() : _PluginTray();

  /// Tizim belgini ko'rsata oladimi. Linux'da ba'zi ish stollarida bunday joy yo'q.
  ValueListenable<bool> get available;

  Future<void> start({required void Function(String? token) onOpen, required VoidCallback onQuit});

  Future<void> update({required bool unread, required TrayLabels labels});

  Future<void> dispose();
}

const _openKey = 'open';
const _quitKey = 'quit';
const _macIconSize = 18;

class _PluginTray with TrayListener implements SystemTray {
  final _available = ValueNotifier<bool>(false);
  void Function(String? token)? _onOpen;
  VoidCallback? _onQuit;
  bool? _unread;
  TrayLabels? _labels;

  @override
  ValueListenable<bool> get available => _available;

  @override
  Future<void> start({required void Function(String? token) onOpen, required VoidCallback onQuit}) async {
    _onOpen = onOpen;
    _onQuit = onQuit;
    trayManager.addListener(this);
  }

  @override
  Future<void> update({required bool unread, required TrayLabels labels}) async {
    try {
      if (unread != _unread) {
        _unread = unread;
        final suffix = unread ? '_unread' : '';
        if (defaultTargetPlatform == TargetPlatform.macOS) {
          await trayManager.setIcon('assets/tray/tray_template$suffix.png', isTemplate: true, iconSize: _macIconSize);
        } else {
          await trayManager.setIcon('assets/tray/tray$suffix.ico');
        }
        await trayManager.setToolTip('Portfly');
      }
      if (labels != _labels) {
        _labels = labels;
        await trayManager.setContextMenu(
          Menu(
            items: [
              MenuItem(key: _openKey, label: labels.open),
              MenuItem.separator(),
              MenuItem(key: _quitKey, label: labels.quit),
            ],
          ),
        );
      }
      _available.value = true;
    } catch (e) {
      debugPrint('SystemTray: $e');
    }
  }

  @override
  void onTrayIconMouseDown() => _onOpen?.call(null);

  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == _openKey) _onOpen?.call(null);
    if (menuItem.key == _quitKey) _onQuit?.call();
  }

  @override
  Future<void> dispose() async {
    trayManager.removeListener(this);
    if (!_available.value) return;
    _available.value = false;
    await trayManager.destroy();
  }
}
