import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../icons/app_icon.dart';
import '../network/error_text.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry, this.padding = const EdgeInsets.symmetric(vertical: 36, horizontal: 16)});

  final Object? error;
  final VoidCallback? onRetry;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.dangerTint, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: AppIcon(AppIcons.alertTriangle, size: 22, strokeWidth: 1.8, color: c.dangerText),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              errorText(l10n, error),
              textAlign: TextAlign.center,
              style: AppText.bodyLg.copyWith(fontWeight: FontWeight.w600, color: c.textBody),
            ),
          ),
          if (onRetry != null) ...[const SizedBox(height: 14), AppButton(label: l10n.retry, icon: AppIcons.rotateCcw, onPressed: onRetry)],
        ],
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = AppRadius.xxl, this.color});

  final double? width;
  final double? height;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: color ?? context.colors.surface, borderRadius: AppRadius.all(radius)),
  );
}

class NetPhoto extends StatelessWidget {
  const NetPhoto({super.key, required this.url, required this.placeholder, this.fit = BoxFit.cover});

  final String? url;
  final Widget placeholder;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final src = url;
    if (src == null || src.isEmpty) return placeholder;
    return CachedNetworkImage(
      imageUrl: src,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );
  }
}
