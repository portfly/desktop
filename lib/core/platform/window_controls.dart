import 'package:flutter/foundation.dart';

enum WindowEdge { top, bottom, left, right, topLeft, topRight, bottomLeft, bottomRight }

abstract class WindowControls implements Listenable {
  bool get maximized;
  bool get fullscreen;

  Future<void> minimize();

  Future<void> toggleMaximize();

  Future<void> close();

  Future<void> startDragging();

  Future<void> startResizing(WindowEdge edge);

  Future<void> showSystemMenu();
}
