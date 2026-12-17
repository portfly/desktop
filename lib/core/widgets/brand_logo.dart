import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 26, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mark = SvgPicture.asset('assets/brand/portfly.svg', width: size, height: size);
    if (!showName) return Semantics(label: 'Portfly', child: mark);
    return Semantics(
      label: 'Portfly',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(width: size * 0.35),
          Text(
            'Portfly',
            style: AppText.title.copyWith(fontSize: size * 0.8, fontWeight: FontWeight.w700, color: c.textStrong),
          ),
        ],
      ),
    );
  }
}
