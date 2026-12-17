import 'package:flutter/material.dart';

import '../format/formatters.dart';
import '../icons/app_icon.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'state_views.dart';

class MoneyText extends StatelessWidget {
  const MoneyText(this.value, {super.key, required this.currency, this.style, this.strong = false, this.color, this.showCurrency = true});

  final num value;
  final String currency;
  final TextStyle? style;
  final bool strong;
  final Color? color;
  final bool showCurrency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = (style ?? DefaultTextStyle.of(context).style).merge(
      TextStyle(
        fontWeight: strong ? FontWeight.w700 : null,
        color: color ?? (strong ? c.textStrong : null),
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Text.rich(
      TextSpan(
        text: formatMoney(value),
        children: [
          if (showCurrency && currency.isNotEmpty)
            TextSpan(
              text: ' $currency',
              style: TextStyle(fontSize: (base.fontSize ?? 14) * 0.85, fontWeight: FontWeight.w500, color: c.textDim),
            ),
        ],
      ),
      style: base,
      maxLines: 1,
      softWrap: false,
      textDirection: TextDirection.ltr,
    );
  }
}

class KeyHint extends StatelessWidget {
  const KeyHint(this.keys, {super.key, this.outlined = false});

  final String keys;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (outlined) {
      final color = DefaultTextStyle.of(context).style.color ?? c.textMuted;
      return Opacity(
        opacity: 0.7,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: AppRadius.all(6),
          ),
          child: Text(
            keys,
            style: AppText.micro.copyWith(color: color, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: AppRadius.all(6),
        boxShadow: [BoxShadow(color: c.surface4, offset: const Offset(0, 1))],
      ),
      child: Text(keys, style: AppText.micro.copyWith(color: c.textFaint)),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.photo, this.size = 36, this.square = false});

  final String name;
  final String? photo;
  final double size;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hash = name.runes.fold<int>(7, (h, ch) => (h * 31 + ch) & 0xFFFFFFFF);
    final tone = c.chart[hash % c.chart.length];
    final initials = initialsOf(name);
    final radius = AppRadius.all(square ? size * 0.3 : size / 2);
    final letters = _letters(context, initials, tone);
    if (photo != null && photo!.isNotEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: size,
          height: size,
          child: NetPhoto(url: photo, placeholder: letters),
        ),
      );
    }
    return letters;
  }

  Widget _letters(BuildContext context, String initials, Color tone) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.surface3, borderRadius: AppRadius.all(square ? size * 0.3 : size / 2)),
      child: initials.isEmpty
          ? AppIcon(AppIcons.user, size: size * 0.45, color: c.textFaint)
          : Text(
              initials,
              style: AppText.body.copyWith(fontSize: size * 0.38, fontWeight: FontWeight.w700, color: tone, height: 1),
            ),
    );
  }
}

enum BadgeTone { neutral, accent, success, warning, danger, info }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.tone = BadgeTone.neutral, this.icon});

  final String label;
  final BadgeTone tone;
  final AppIcons? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = switch (tone) {
      BadgeTone.neutral => (c.surface3, c.textMuted),
      BadgeTone.accent => (c.accentTint, c.accentSoft),
      BadgeTone.success => (c.successTint, c.success),
      BadgeTone.warning => (c.warningTint, c.warning),
      BadgeTone.danger => (c.dangerTint, c.dangerText),
      BadgeTone.info => (c.infoTint, c.info),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.all(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[AppIcon(icon!, size: 13, strokeWidth: 2, color: fg), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: fg, height: 1),
            ),
          ),
        ],
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge(this.text, {super.key, this.size = 20, this.accent = false});

  final String text;
  final double size;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: BoxConstraints(minWidth: size),
      height: size,
      padding: EdgeInsets.symmetric(horizontal: size * 0.3),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: accent ? c.accent : c.surface2, borderRadius: AppRadius.all(size / 2)),
      child: Text(
        text,
        style: AppText.small.copyWith(
          fontSize: size >= 26 ? 13 : 12,
          fontWeight: accent ? FontWeight.w700 : FontWeight.w600,
          color: accent ? Colors.white : c.textSecondary,
          height: 1,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.hint, this.padding = const EdgeInsets.symmetric(vertical: 36, horizontal: 16)});

  final AppIcons icon;
  final String title;
  final String? hint;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.surface3, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: AppIcon(icon, size: 22, strokeWidth: 1.6, color: c.textFaint),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.bodyLg.copyWith(fontWeight: FontWeight.w600, color: c.textBody),
          ),
          if (hint != null && hint!.isNotEmpty) ...[
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                hint!,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: c.textDim, height: 1.55),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppText.small.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6, color: context.colors.textFaint),
  );
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: accent ? c.accentTint : c.surface2, borderRadius: AppRadius.all(14)),
      child: Text(
        label,
        style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: accent ? c.accentSoft : c.textSecondary),
      ),
    );
  }
}

class TagWrap extends StatelessWidget {
  const TagWrap(this.labels, {super.key, this.accent = false});

  final List<String> labels;
  final bool accent;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 6, runSpacing: 6, children: [for (final l in labels) TagChip(l, accent: accent)]);
}

class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(height: size, width: size);
}
