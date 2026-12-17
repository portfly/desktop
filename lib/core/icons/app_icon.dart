import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_icons.g.dart';

export 'app_icons.g.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 20, this.strokeWidth = 1.7, this.color});

  final AppIcons icon;
  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return SvgPicture(
      _StrokeIconLoader(icon.asset, strokeWidth),
      width: size,
      height: size,
      matchTextDirection: icon.directional,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

class _StrokeIconLoader extends SvgAssetLoader {
  const _StrokeIconLoader(super.assetName, this.strokeWidth);

  final double strokeWidth;

  static final _rootStroke = RegExp(r'(<svg[^>]*?)stroke-width="[\d.]+"');

  @override
  String provideSvg(ByteData? message) {
    final svg = utf8.decode(Uint8List.sublistView(message!));
    return svg.replaceFirstMapped(_rootStroke, (m) => '${m[1]}stroke-width="$strokeWidth"');
  }

  @override
  SvgCacheKey cacheKey(BuildContext? context) => SvgCacheKey(keyData: (assetName, strokeWidth), colorMapper: null);

  @override
  int get hashCode => Object.hash(assetName, strokeWidth);

  @override
  bool operator ==(Object other) => other is _StrokeIconLoader && other.assetName == assetName && other.strokeWidth == strokeWidth;
}
