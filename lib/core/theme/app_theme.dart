import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: brightness).copyWith(
      primary: c.accent,
      onPrimary: AppColors.white,
      secondary: c.accentSoft,
      error: c.danger,
      surface: c.surface,
      onSurface: c.text,
      outline: c.border,
      outlineVariant: c.borderSoft,
    );

    final base = ThemeData(useMaterial3: true, brightness: brightness, colorScheme: scheme, fontFamily: AppText.family, extensions: [c]);

    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      dividerColor: c.borderSoft,
      textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text, fontFamily: AppText.family),
      textSelectionTheme: TextSelectionThemeData(cursorColor: c.accent, selectionColor: c.accentLine, selectionHandleColor: c.accent),
      iconTheme: IconThemeData(color: c.textMuted, size: 20),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(color: c.textStrong, borderRadius: AppRadius.all(AppRadius.sm)),
        textStyle: AppText.small.copyWith(color: c.bg, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: c.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.all(AppRadius.xl),
          side: BorderSide(color: c.border),
        ),
        textStyle: AppText.body.copyWith(color: c.text),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(10),
        thumbColor: WidgetStatePropertyAll(c.surface4),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent, elevation: 0),
      dialogTheme: const DialogThemeData(backgroundColor: Colors.transparent, elevation: 0),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
