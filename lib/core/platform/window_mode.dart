import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import '../layout/breakpoints.dart';
import '../storage/key_value_store.dart';
import 'window_controls.dart';

const _boundsKey = 'portfly.window.bounds';
const _saveDelay = Duration(milliseconds: 400);
const _leaveFullscreenLimit = Duration(seconds: 2);
const _nativeWindow = MethodChannel('portfly/window');

abstract class WindowMode {
  factory WindowMode.forPlatform() {
    if (kIsWeb) return NoopWindowMode();
    return switch (defaultTargetPlatform) {
      TargetPlatform.linux || TargetPlatform.macOS || TargetPlatform.windows => _DesktopWindowMode(),
      _ => NoopWindowMode(),
    };
  }

  bool get supported;

  ValueChanged<bool>? onExternalChange;

  /// Oyna yopilmoqchi (X, Alt+F4). Berilmagan bo'lsa ilova butunlay chiqadi.
  AsyncCallback? onCloseRequest;

  Future<void> init({required bool fullscreen, required KeyValueStore store, bool hidden = false});

  Future<void> setFullscreen(bool value);

  /// Yashirilgan, yig'ilgan yoki orqada qolgan oynani oldinga chiqaradi.
  Future<void> show({String? token});

  Future<void> hide();

  Future<void> quit();

  WindowControls? get controls;
}

class NoopWindowMode implements WindowMode {
  @override
  bool get supported => false;

  @override
  ValueChanged<bool>? onExternalChange;

  @override
  AsyncCallback? onCloseRequest;

  @override
  Future<void> init({required bool fullscreen, required KeyValueStore store, bool hidden = false}) async {}

  @override
  Future<void> setFullscreen(bool value) async {}

  @override
  Future<void> show({String? token}) async {}

  @override
  Future<void> hide() async {}

  @override
  Future<void> quit() async {}

  @override
  WindowControls? get controls => null;
}

class _DesktopWindowMode with WindowListener, ChangeNotifier implements WindowMode, WindowControls {
  bool _fullscreen = false;
  bool _maximized = false;
  KeyValueStore? _store;
  Timer? _saveTimer;
  AsyncCallback? _prepare;
  Completer<void>? _leftFullscreen;

  @override
  bool get supported => true;

  @override
  WindowControls get controls => this;

  @override
  bool get fullscreen => _fullscreen;

  @override
  bool get maximized => _maximized;

  @override
  ValueChanged<bool>? onExternalChange;

  @override
  AsyncCallback? onCloseRequest;

  @override
  Future<void> init({required bool fullscreen, required KeyValueStore store, bool hidden = false}) async {
    _store = store;
    await windowManager.ensureInitialized();
    windowManager.addListener(this);
    const options = WindowOptions(
      title: 'Portfly',
      minimumSize: Size(kMinWindowWidth, kMinWindowHeight),
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: true,
    );
    final saved = store.readJson(_boundsKey);
    _prepare = () => fullscreen ? windowManager.setFullScreen(true) : _restore(saved);
    await windowManager.waitUntilReadyToShow(options);
    await windowManager.setPreventClose(true);
    _fullscreen = fullscreen;
    if (hidden) return;
    await show();
    final maximized = await windowManager.isMaximized();
    if (!_maximized) _setMaximized(maximized);
  }

  /// Oxirgi oyna holati: kattalashtirilgan bo'lsa yana kattalashadi, aks holda saqlangan o'lcham va joy tiklanadi.
  Future<void> _restore(Map<String, Object?>? saved) async {
    final width = math.max((saved?['width'] as num?)?.toDouble() ?? 0, kMinWindowWidth);
    final height = math.max((saved?['height'] as num?)?.toDouble() ?? 0, kMinWindowHeight);
    if (saved?['width'] != null && saved?['height'] != null) {
      final x = (saved?['x'] as num?)?.toDouble();
      final y = (saved?['y'] as num?)?.toDouble();
      if (x != null && y != null && x >= 0 && y >= 0) {
        await windowManager.setBounds(Rect.fromLTWH(x, y, width, height));
      } else {
        await windowManager.setSize(Size(width, height));
        await windowManager.center();
      }
    }
    if (saved == null || saved['maximized'] == true) await windowManager.maximize();
  }

  void _saveSoon() {
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, _save);
  }

  Future<void> _save() async {
    final store = _store;
    if (store == null || _fullscreen) return;
    final maximized = await windowManager.isMaximized();
    final previous = store.readJson(_boundsKey) ?? const {};
    if (maximized) {
      await store.writeJson(_boundsKey, {...previous, 'maximized': true});
      return;
    }
    final bounds = await windowManager.getBounds();
    await store.writeJson(_boundsKey, {'maximized': false, 'x': bounds.left, 'y': bounds.top, 'width': bounds.width, 'height': bounds.height});
  }

  @override
  Future<void> show({String? token}) async {
    final prepare = _prepare;
    _prepare = null;
    await prepare?.call();
    if (defaultTargetPlatform == TargetPlatform.linux) {
      await _nativeWindow.invokeMethod<void>('present', token);
      return;
    }
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  }

  @override
  Future<void> hide() async {
    if (_fullscreen && defaultTargetPlatform == TargetPlatform.macOS) {
      final left = _leftFullscreen = Completer<void>();
      await windowManager.setFullScreen(false);
      await left.future.timeout(_leaveFullscreenLimit, onTimeout: () {});
      _leftFullscreen = null;
    }
    await windowManager.hide();
  }

  @override
  Future<void> quit() => windowManager.destroy();

  @override
  void onWindowClose() {
    final request = onCloseRequest;
    request == null ? quit() : request();
  }

  @override
  void onWindowResized() => _saveSoon();

  @override
  void onWindowMoved() => _saveSoon();

  @override
  Future<void> setFullscreen(bool value) async {
    if (value == _fullscreen) return;
    _fullscreen = value;
    notifyListeners();
    await windowManager.setFullScreen(value);
  }

  @override
  Future<void> minimize() => windowManager.minimize();

  @override
  Future<void> toggleMaximize() async {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }

  @override
  Future<void> close() => windowManager.close();

  @override
  Future<void> startDragging() => windowManager.startDragging();

  @override
  Future<void> startResizing(WindowEdge edge) => windowManager.startResizing(switch (edge) {
    WindowEdge.top => ResizeEdge.top,
    WindowEdge.bottom => ResizeEdge.bottom,
    WindowEdge.left => ResizeEdge.left,
    WindowEdge.right => ResizeEdge.right,
    WindowEdge.topLeft => ResizeEdge.topLeft,
    WindowEdge.topRight => ResizeEdge.topRight,
    WindowEdge.bottomLeft => ResizeEdge.bottomLeft,
    WindowEdge.bottomRight => ResizeEdge.bottomRight,
  });

  @override
  Future<void> showSystemMenu() async {
    if (defaultTargetPlatform != TargetPlatform.macOS) await windowManager.popUpWindowMenu();
  }

  @override
  void onWindowMaximize() {
    _setMaximized(true);
    _saveSoon();
  }

  @override
  void onWindowUnmaximize() {
    _setMaximized(false);
    _saveSoon();
  }

  void _setMaximized(bool value) {
    if (value == _maximized) return;
    _maximized = value;
    notifyListeners();
  }

  @override
  void onWindowEnterFullScreen() => _external(true);

  @override
  void onWindowLeaveFullScreen() {
    _leftFullscreen?.complete();
    _leftFullscreen = null;
    _external(false);
  }

  void _external(bool value) {
    if (value == _fullscreen) return;
    _fullscreen = value;
    notifyListeners();
    onExternalChange?.call(value);
  }
}
