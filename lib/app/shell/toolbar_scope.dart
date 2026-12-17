import 'package:flutter/widgets.dart';

import '../../core/layout/toolbar_density.dart';
import 'window_caption.dart';

/// Sahifa toolbar'i: oddiy oynada ixcham, fullscreen'da yanada ixcham boshqaruvlar.
class ToolbarScope extends StatelessWidget {
  const ToolbarScope({super.key, required this.padding, required this.child});

  static const double _regularGap = 6;
  static const double _fullscreenGap = 2;

  final EdgeInsetsGeometry padding;
  final Widget child;

  Widget _scope(bool full) => ToolbarDensity(
    height: full ? ToolbarDensity.fullscreen : ToolbarDensity.regular,
    child: Padding(
      padding: padding.add(EdgeInsets.symmetric(vertical: full ? _fullscreenGap : _regularGap)),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final controls = windowControlsOf(context);
    if (controls == null) return _scope(false);
    return ListenableBuilder(listenable: controls, builder: (context, _) => _scope(controls.fullscreen));
  }
}
