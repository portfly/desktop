import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../layout/toolbar_density.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

enum AppButtonVariant { primary, secondary, ghost, danger, dangerSoft }

enum AppButtonSize {
  sm(height: 34, touchHeight: 44, padding: 12, font: 13, radius: AppRadius.sm, icon: 16),
  md(height: 42, touchHeight: 48, padding: 16, font: 14, radius: AppRadius.md, icon: 18),
  lg(height: 52, touchHeight: 56, padding: 22, font: 16, radius: AppRadius.xl, icon: 20);

  const AppButtonSize({required this.height, required this.touchHeight, required this.padding, required this.font, required this.radius, required this.icon});

  final double height;

  final double touchHeight;
  final double padding;
  final double font;
  final double radius;
  final double icon;
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.secondary,
    this.size = AppButtonSize.md,
    this.icon,
    this.iconRight,
    this.trailing,
    this.block = false,
    this.loading = false,
    this.height,
    this.tooltip,
    this.autofocus = false,
    this.padding,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.size = AppButtonSize.md,
    this.icon,
    this.iconRight,
    this.trailing,
    this.block = false,
    this.loading = false,
    this.height,
    this.tooltip,
    this.autofocus = false,
    this.padding,
  }) : variant = AppButtonVariant.primary;

  const AppButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.size = AppButtonSize.md,
    this.icon,
    this.iconRight,
    this.trailing,
    this.block = false,
    this.loading = false,
    this.height,
    this.tooltip,
    this.autofocus = false,
    this.padding,
  }) : variant = AppButtonVariant.ghost;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final AppIcons? icon;
  final AppIcons? iconRight;
  final Widget? trailing;
  final bool block;
  final bool loading;
  final double? height;
  final String? tooltip;
  final bool autofocus;

  final double? padding;

  ({Color bg, Color fg}) _palette(AppColors c, PressState s) {
    final on = s.active;
    return switch (variant) {
      AppButtonVariant.primary => (bg: on ? c.accentHover : c.accent, fg: AppColors.white),
      AppButtonVariant.secondary => (bg: on ? c.surface3 : c.surface2, fg: on ? c.text : c.textSecondary),
      AppButtonVariant.ghost => (bg: on ? c.surface2 : Colors.transparent, fg: on ? c.text : c.textMuted),
      AppButtonVariant.danger => (bg: on ? Color.lerp(c.danger, Colors.black, 0.06)! : c.danger, fg: AppColors.white),
      AppButtonVariant.dangerSoft => (bg: on ? c.danger : c.dangerTint, fg: on ? AppColors.white : c.dangerText),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null && !loading;
    final density = ToolbarDensity.of(context);
    final h = density?.height ?? context.tap(height ?? size.height, size.touchHeight);
    final font = density == null ? size.font : 13.0;
    final iconSize = density == null ? size.icon : 15.0;
    final gap = density == null ? 8.0 : 6.0;

    return Pressable(
      onTap: enabled ? onPressed : null,
      tooltip: tooltip,
      autofocus: autofocus,
      semanticLabel: label,
      builder: (context, state) {
        final p = _palette(c, state);
        final content = Row(
          mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading) _Spinner(color: p.fg) else if (icon != null) AppIcon(icon!, size: iconSize, strokeWidth: 2, color: p.fg),
            if (loading || icon != null) SizedBox(width: gap),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body.copyWith(fontSize: font, fontWeight: density == null ? FontWeight.w600 : FontWeight.w500, color: p.fg, height: 1),
              ),
            ),
            if (iconRight != null) ...[SizedBox(width: gap), AppIcon(iconRight!, size: iconSize, strokeWidth: 2, color: p.fg)],
            if (trailing != null) ...[
              const SizedBox(width: 8),
              DefaultTextStyle.merge(
                style: TextStyle(color: p.fg),
                child: IconTheme.merge(
                  data: IconThemeData(color: p.fg),
                  child: trailing!,
                ),
              ),
            ],
          ],
        );

        final button = AnimatedOpacity(
          duration: AppDurations.fast,
          opacity: onPressed == null ? 0.5 : 1,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            height: h,
            width: block ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: padding ?? (density == null ? size.padding : 12)),
            decoration: BoxDecoration(
              color: p.bg,
              borderRadius: AppRadius.all(density == null ? size.radius : ToolbarDensity.radius),
              border: state.focused ? Border.all(color: c.accentLine, width: 2, strokeAlign: BorderSide.strokeAlignOutside) : null,
            ),
            child: content,
          ),
        );
        return density == null ? button : TapArea(child: button);
      },
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: color));
}
