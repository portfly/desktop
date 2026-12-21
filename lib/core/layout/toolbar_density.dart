import 'package:flutter/widgets.dart';

import 'breakpoints.dart';

/// Sahifa toolbar'idagi boshqaruvlar: ko'rinishi ixcham (height), bosish maydoni esa doim kTouchTarget.
class ToolbarDensity extends InheritedWidget {
  const ToolbarDensity({super.key, required this.height, required super.child});

  static const double regular = 32;
  static const double fullscreen = 28;
  static const double radius = 8;

  final double height;

  static ToolbarDensity? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ToolbarDensity>();

  @override
  bool updateShouldNotify(ToolbarDensity oldWidget) => oldWidget.height != height;
}

class TapArea extends StatelessWidget {
  const TapArea({super.key, required this.child, this.width});

  final Widget child;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: kTouchTarget,
    width: width,
    child: Center(widthFactor: width == null ? 1 : null, child: child),
  );
}
