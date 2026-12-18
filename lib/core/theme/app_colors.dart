import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.accent,
    required this.accentSoft,
    required this.accentHover,
    required this.accentTint,
    required this.accentLine,
    required this.danger,
    required this.dangerTint,
    required this.dangerText,
    required this.success,
    required this.successTint,
    required this.warning,
    required this.warningTint,
    required this.info,
    required this.infoTint,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.surface4,
    required this.border,
    required this.borderSoft,
    required this.text,
    required this.textStrong,
    required this.textBody,
    required this.textLabel,
    required this.textSecondary,
    required this.textMuted,
    required this.textDim,
    required this.textFaint,
    required this.iconFaint,
    required this.link,
    required this.brandMark,
    required this.overlay,
    required this.shadow,
    required this.chart,
  });

  static const _accent = Color(0xFF204ECF);
  static const _danger = Color(0xFFDC2626);
  static const _success = Color(0xFF16A34A);
  static const _warning = Color(0xFFF59E0B);
  static const _info = Color(0xFF0D9488);

  static const white = Color(0xFFFFFFFF);
  static const brandBlue = Color(0xFF2B4EFF);
  static const statusGreen = Color(0xFF15803D);
  static const statusRed = Color(0xFFDC2626);
  static const statusAmber = Color(0xFFB45309);
  static const statusTeal = Color(0xFF0F766E);
  static const statusBlue = Color(0xFF204ECF);
  static const statusGray = Color(0xFF64748B);

  static final light = AppColors(
    accent: _accent,
    accentSoft: const Color(0xFF1A3FA6),
    accentHover: const Color(0xFF1A3FA6),
    accentTint: _accent.withValues(alpha: 0.16),
    accentLine: _accent.withValues(alpha: 0.42),
    danger: _danger,
    dangerTint: _danger.withValues(alpha: 0.14),
    dangerText: const Color(0xFFDC2626),
    success: const Color(0xFF16A34A),
    successTint: _success.withValues(alpha: 0.15),
    warning: const Color(0xFFB45309),
    warningTint: _warning.withValues(alpha: 0.16),
    info: const Color(0xFF0F766E),
    infoTint: _info.withValues(alpha: 0.15),
    bg: const Color(0xFFF0F4F9),
    surface: const Color(0xFFFFFFFF),
    surface2: const Color(0xFFF6F8FC),
    surface3: const Color(0xFFFAFBFE),
    surface4: const Color(0xFFE3E8F1),
    border: const Color(0xFFDCE2EC),
    borderSoft: const Color(0xFFE3E8F1),
    text: const Color(0xFF2D2D3F),
    textStrong: const Color(0xFF1A1A2E),
    textBody: const Color(0xFF2D2D3F),
    textLabel: const Color(0xFF2D2D3F),
    textSecondary: const Color(0xFF555570),
    textMuted: const Color(0xFF6E6E84),
    textDim: const Color(0xFF6E6E84),
    textFaint: const Color(0xFFA2A2B4),
    iconFaint: const Color(0xFFA2A2B4),
    link: const Color(0xFF204ECF),
    brandMark: brandBlue,
    overlay: const Color(0x850A0C14),
    shadow: const Color(0x47000000),
    chart: const [Color(0xFF6A5FD8), Color(0xFF2A9A80), Color(0xFFC96F22), Color(0xFFC94D8C), Color(0xFF3F80D0), Color(0xFF7F8F20)],
  );

  static final dark = AppColors(
    accent: const Color(0xFF3D5FD6),
    accentSoft: const Color(0xFF7F9AF5),
    accentHover: const Color(0xFF4A6AE0),
    accentTint: _accent.withValues(alpha: 0.16),
    accentLine: _accent.withValues(alpha: 0.42),
    danger: _danger,
    dangerTint: _danger.withValues(alpha: 0.14),
    dangerText: const Color(0xFFF07070),
    success: const Color(0xFF5AD17A),
    successTint: _success.withValues(alpha: 0.15),
    warning: const Color(0xFFF2C14E),
    warningTint: _warning.withValues(alpha: 0.16),
    info: const Color(0xFF5EEAD4),
    infoTint: _info.withValues(alpha: 0.15),
    bg: const Color(0xFF131320),
    surface: const Color(0xFF1C1C28),
    surface2: const Color(0xFF242433),
    surface3: const Color(0xFF20202D),
    surface4: const Color(0xFF33334A),
    border: const Color(0xFF33334A),
    borderSoft: const Color(0xFF2A2A3C),
    text: const Color(0xFFD6D6E0),
    textStrong: const Color(0xFFECECF3),
    textBody: const Color(0xFFD6D6E0),
    textLabel: const Color(0xFFD6D6E0),
    textSecondary: const Color(0xFFABABBD),
    textMuted: const Color(0xFF8F8FA5),
    textDim: const Color(0xFF8F8FA5),
    textFaint: const Color(0xFF5F5F76),
    iconFaint: const Color(0xFF5F5F76),
    link: const Color(0xFF7F9AF5),
    brandMark: white,
    overlay: const Color(0x850A0C14),
    shadow: const Color(0x73000000),
    chart: const [Color(0xFF7D74E2), Color(0xFF2FA284), Color(0xFFC97A2E), Color(0xFFCF5F97), Color(0xFF4B8BD6), Color(0xFF8C9E2C)],
  );

  final Color accent;
  final Color accentSoft;
  final Color accentHover;
  final Color accentTint;
  final Color accentLine;
  final Color danger;
  final Color dangerTint;
  final Color dangerText;
  final Color success;
  final Color successTint;
  final Color warning;
  final Color warningTint;
  final Color info;
  final Color infoTint;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color surface4;
  final Color border;
  final Color borderSoft;
  final Color text;
  final Color textStrong;
  final Color textBody;
  final Color textLabel;
  final Color textSecondary;
  final Color textMuted;
  final Color textDim;
  final Color textFaint;
  final Color iconFaint;
  final Color link;
  final Color brandMark;
  final Color overlay;
  final Color shadow;

  final List<Color> chart;

  Color toneOf(String name) => chart[name.runes.fold<int>(7, (hash, ch) => (hash * 31 + ch) & 0xFFFFFFFF) % chart.length];

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      accent: c(accent, other.accent),
      accentSoft: c(accentSoft, other.accentSoft),
      accentHover: c(accentHover, other.accentHover),
      accentTint: c(accentTint, other.accentTint),
      accentLine: c(accentLine, other.accentLine),
      danger: c(danger, other.danger),
      dangerTint: c(dangerTint, other.dangerTint),
      dangerText: c(dangerText, other.dangerText),
      success: c(success, other.success),
      successTint: c(successTint, other.successTint),
      warning: c(warning, other.warning),
      warningTint: c(warningTint, other.warningTint),
      info: c(info, other.info),
      infoTint: c(infoTint, other.infoTint),
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      surface2: c(surface2, other.surface2),
      surface3: c(surface3, other.surface3),
      surface4: c(surface4, other.surface4),
      border: c(border, other.border),
      borderSoft: c(borderSoft, other.borderSoft),
      text: c(text, other.text),
      textStrong: c(textStrong, other.textStrong),
      textBody: c(textBody, other.textBody),
      textLabel: c(textLabel, other.textLabel),
      textSecondary: c(textSecondary, other.textSecondary),
      textMuted: c(textMuted, other.textMuted),
      textDim: c(textDim, other.textDim),
      textFaint: c(textFaint, other.textFaint),
      iconFaint: c(iconFaint, other.iconFaint),
      link: c(link, other.link),
      brandMark: c(brandMark, other.brandMark),
      overlay: c(overlay, other.overlay),
      shadow: c(shadow, other.shadow),
      chart: [for (var i = 0; i < chart.length; i++) c(chart[i], other.chart[i])],
    );
  }
}
