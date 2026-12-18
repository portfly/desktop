import 'package:flutter/material.dart';

import '../../../../core/icons/app_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/board.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/user_badges.dart';
import '../../../../core/layout/page_width.dart';

const double _sideWidth = 360;
const double _twoColumnWidth = 900;

List<Widget> _gapped(List<Widget> children) => [
  for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 14), children[i]],
];

class PortScroll extends StatelessWidget {
  const PortScroll({super.key, required this.children, this.onRefresh, this.maxWidth = kPageMaxWidth});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final list = PageWidth(
      maxWidth: maxWidth,
      builder: (context, inset) =>
          ListView(physics: const AlwaysScrollableScrollPhysics(), padding: inset + const EdgeInsets.fromLTRB(16, 16, 16, 32), children: _gapped(children)),
    );
    return onRefresh == null ? list : RefreshIndicator(color: context.colors.accent, onRefresh: onRefresh!, child: list);
  }
}

/// Keng ekranda asosiy ustun va yon panel, tor ekranda ketma-ket.
class PortColumns extends StatelessWidget {
  const PortColumns({super.key, required this.main, required this.side, this.onRefresh, this.equal = false});

  final List<Widget> main;
  final List<Widget> side;
  final Future<void> Function()? onRefresh;
  final bool equal;

  @override
  Widget build(BuildContext context) {
    final sideColumn = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _gapped(side));
    if (side.isEmpty) return PortScroll(onRefresh: onRefresh, maxWidth: kNarrowPageMaxWidth, children: main);
    if (!context.boardWide) return PortScroll(onRefresh: onRefresh, children: [...main, ...side]);
    return PortScroll(
      onRefresh: onRefresh,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _gapped(main)),
            ),
            const SizedBox(width: 14),
            if (equal) Expanded(child: sideColumn) else SizedBox(width: _sideWidth, child: sideColumn),
          ],
        ),
      ],
    );
  }
}

class PortGrid extends StatelessWidget {
  const PortGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth >= _twoColumnWidth ? (box.maxWidth - 14) / 2 : box.maxWidth;
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [for (final child in children) SizedBox(width: width, child: child)],
      );
    },
  );
}

class PortCard extends StatelessWidget {
  const PortCard({super.key, this.title, this.subtitle, this.action, required this.child, this.padding = const EdgeInsets.all(16)});

  final String? title;
  final String? subtitle;
  final Widget? action;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.xxl),
        border: Border.all(color: c.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title!, style: AppText.title.copyWith(color: c.textStrong)),
                      if (subtitle != null) Text(subtitle!, style: AppText.small.copyWith(color: c.textDim)),
                    ],
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

class PortProgress extends StatelessWidget {
  const PortProgress({super.key, required this.percent, this.height = 6, this.color});

  final int percent;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: height,
      decoration: BoxDecoration(color: c.surface4, borderRadius: AppRadius.all(height / 2)),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: (percent.clamp(0, 100)) / 100,
        child: Container(
          decoration: BoxDecoration(color: color ?? c.accent, borderRadius: AppRadius.all(height / 2)),
        ),
      ),
    );
  }
}

class PortLogo extends StatelessWidget {
  const PortLogo({super.key, required this.name, required this.id, this.size = 44});

  final String name;
  final int id;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = c.chart[id.abs() % c.chart.length];
    final initials = initialsOf(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tone.withValues(alpha: 0.16), borderRadius: AppRadius.all(size * 0.28)),
      child: Text(
        initials,
        style: AppText.body.copyWith(fontSize: size * 0.36, fontWeight: FontWeight.w700, color: tone, height: 1),
      ),
    );
  }
}

class FactRow extends StatelessWidget {
  const FactRow({super.key, required this.label, this.value, this.child});

  final String label;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(label, style: AppText.caption.copyWith(color: c.textDim)),
          ),
          Expanded(
            child: child ?? Text(value ?? '', style: AppText.body.copyWith(color: c.text)),
          ),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.hint, this.valueColor});

  final String label;
  final String value;
  final String? hint;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.xl),
        border: Border.all(color: c.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.small.copyWith(color: c.textDim)),
          const SizedBox(height: 4),
          Text(value, style: AppText.h2.copyWith(color: valueColor ?? c.textStrong)),
          if (hint != null) ...[const SizedBox(height: 2), Text(hint!, style: AppText.small.copyWith(color: c.textFaint))],
        ],
      ),
    );
  }
}

class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= 640 ? 4 : 2;
      final width = (box.maxWidth - (columns - 1) * 10) / columns;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [for (final t in tiles) SizedBox(width: width, child: t)],
      );
    },
  );
}

class BarRow extends StatelessWidget {
  const BarRow({super.key, required this.label, required this.fraction, required this.value, this.color});

  final String label;
  final double fraction;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PortProgress(percent: (fraction * 100).round(), height: 8, color: color),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class PortPerson extends StatelessWidget {
  const PortPerson({super.key, required this.name, this.photo, this.subtitle, this.verified = false, this.trailing, this.size = 36, this.tag});

  final String name;
  final String? photo;
  final String? subtitle;
  final bool verified;
  final Widget? trailing;
  final double size;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          UserAvatar(name: name, photo: photo, size: size),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                      ),
                    ),
                    if (verified) const UserBadges(badges: ['verified'], size: 15),
                    if (tag != null) ...[const SizedBox(width: 6), Text(tag!, style: AppText.small.copyWith(color: c.textFaint))],
                  ],
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small.copyWith(color: c.textDim),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class Divided extends StatelessWidget {
  const Divided({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: c.borderSoft),
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: children[i]),
        ],
      ],
    );
  }
}

class PortNote extends StatelessWidget {
  const PortNote({super.key, required this.icon, required this.text, this.danger = false});

  final AppIcons icon;
  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: danger ? c.dangerTint : c.surface2, borderRadius: AppRadius.all(AppRadius.lg)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(icon, size: 16, color: danger ? c.dangerText : c.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: AppText.caption.copyWith(color: danger ? c.dangerText : c.textSecondary, height: 1.45)),
          ),
        ],
      ),
    );
  }
}
