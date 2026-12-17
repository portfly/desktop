import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const double kPageMaxWidth = 1200;
const double kNarrowPageMaxWidth = 760;

/// Sahifa mazmunini [maxWidth] kenglikda markazga qo'yadi: ro'yxat to'liq kenglikda qoladi (scroll oyna chetida),
/// [builder] esa ikki chetga qo'shiladigan bo'sh joyni oladi.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, this.maxWidth = kPageMaxWidth, required this.builder});

  final double maxWidth;
  final Widget Function(BuildContext context, EdgeInsets inset) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) => builder(context, EdgeInsets.symmetric(horizontal: math.max(0, (box.maxWidth - maxWidth) / 2))));
  }
}
