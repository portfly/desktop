import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../theme/app_theme.dart';
import '../layout/toolbar_density.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

enum AppIconButtonVariant { ghost, surface, danger }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.variant = AppIconButtonVariant.ghost,
    this.size = 44,
    this.iconSize = 19,
    this.round = false,
    this.dot = false,
    this.color,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final double size;
  final double iconSize;
  final bool round;
  final bool dot;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final density = ToolbarDensity.of(context);
    final size = density?.height ?? context.tap(this.size);
    return Pressable(
      onTap: onPressed,
      tooltip: label,
      semanticLabel: label,
      builder: (context, s) {
        final (Color bg, Color fg) = switch (variant) {
          AppIconButtonVariant.ghost => (s.active ? c.surface2 : Colors.transparent, s.active ? c.text : (color ?? c.textMuted)),
          AppIconButtonVariant.surface => (s.active ? c.surface2 : c.surface, s.active ? c.text : (color ?? c.textMuted)),
          AppIconButtonVariant.danger => (s.active ? c.dangerTint : Colors.transparent, s.active ? c.dangerText : (color ?? c.textFaint)),
        };
        final button = AnimatedOpacity(
          duration: AppDurations.fast,
          opacity: onPressed == null ? 0.4 : 1,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadius.all(
                round ? size / 2 : (density != null ? ToolbarDensity.radius : (variant == AppIconButtonVariant.surface ? AppRadius.lg : AppRadius.md)),
              ),
              border: s.focused ? Border.all(color: c.accentLine, width: 2) : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(icon, size: density == null ? iconSize : iconSize - 1, strokeWidth: 1.8, color: fg),
                if (dot)
                  PositionedDirectional(
                    top: size * 0.25,
                    end: size * 0.27,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
          ),
        );
        return density == null ? button : TapArea(width: size + 6, child: button);
      },
    );
  }
}
