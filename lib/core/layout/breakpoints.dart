import 'package:flutter/material.dart';

enum ScreenSize {
  compact,

  medium,

  expanded;

  static const double mediumMin = 600;
  static const double expandedMin = 1024;

  static ScreenSize of(double width) => width >= expandedMin
      ? expanded
      : width >= mediumMin
      ? medium
      : compact;

  bool get isCompact => this == compact;
  bool get isExpanded => this == expanded;
}

const double kSheetBreakpoint = 640;

const double kMinWindowWidth = 760;
const double kMinWindowHeight = 560;

const double kTouchTarget = 44;

extension ScreenSizeContext on BuildContext {
  ScreenSize get screenSize => ScreenSize.of(MediaQuery.sizeOf(this).width);

  bool get hasPrecisePointer {
    final platform = Theme.of(this).platform;
    return platform == TargetPlatform.linux || platform == TargetPlatform.macOS || platform == TargetPlatform.windows;
  }

  // Touch-first on every device (2026-11): finger-sized targets even with a mouse. Keyboard-only extras
  // (hotkey hints) still follow hasPrecisePointer.
  bool get isTouch => true;

  double tap(double size, [double touch = kTouchTarget]) => isTouch && size < touch ? touch : size;
}
