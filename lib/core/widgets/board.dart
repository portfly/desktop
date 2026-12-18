import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'display.dart';
import 'pressable.dart';

const double boardWideWidth = kMinWindowWidth;

extension BoardContext on BuildContext {
  bool get boardWide => MediaQuery.sizeOf(this).width >= boardWideWidth;
}

class BoardColumn {
  const BoardColumn(this.label, this.width);

  final String label;
  final double width;
}

/// Taxta guruhi: rangli sarlavha (yig'iladi) va uning qatorlari.
class BoardGroup extends StatelessWidget {
  const BoardGroup({
    super.key,
    required this.title,
    required this.color,
    required this.count,
    required this.collapsed,
    required this.onToggle,
    required this.children,
    this.columns = const [],
    this.nameLabel = '',
    this.icon,
    this.action,
  });

  final String title;
  final Color color;
  final int count;
  final bool collapsed;
  final VoidCallback onToggle;
  final List<Widget> children;
  final List<BoardColumn> columns;
  final String nameLabel;
  final AppIcons? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Pressable(
                    onTap: onToggle,
                    semanticLabel: title,
                    builder: (context, _) => ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedRotation(
                            turns: collapsed ? -0.25 : 0,
                            duration: AppDurations.fast,
                            child: AppIcon(AppIcons.chevronDown, size: 18, strokeWidth: 2.2, color: color),
                          ),
                          const SizedBox(width: 8),
                          if (icon != null) ...[AppIcon(icon!, size: 17, strokeWidth: 2, color: color), const SizedBox(width: 6)],
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.title.copyWith(color: color),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CountBadge('$count'),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (action != null) ...[const SizedBox(width: 12), action!],
            ],
          ),
        ),
        ClipRect(
          child: AnimatedSize(
            duration: AppDurations.medium,
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: collapsed
                ? const SizedBox(width: double.infinity)
                : Container(
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: AppRadius.all(AppRadius.md),
                      border: Border.all(color: c.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (columns.isNotEmpty) _BoardHeader(color: color, name: nameLabel, columns: columns),
                        ...children,
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _BoardHeader extends StatelessWidget {
  const _BoardHeader({required this.color, required this.name, required this.columns});

  final Color color;
  final String name;
  final List<BoardColumn> columns;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.textMuted);
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: c.surface2,
        border: Border(bottom: BorderSide(color: c.borderSoft)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 5, color: color),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 14),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(name, style: style),
              ),
            ),
          ),
          for (final column in columns)
            Container(
              width: column.width,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                border: BorderDirectional(start: BorderSide(color: c.borderSoft)),
              ),
              child: Text(column.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
            ),
        ],
      ),
    );
  }
}

/// Jadval qatori: chetida guruh rangi, asosiy matn va o'lchami qat'iy katakchalar.
class BoardRow extends StatelessWidget {
  const BoardRow({
    super.key,
    required this.color,
    required this.title,
    required this.cells,
    required this.onTap,
    this.semanticLabel,
    this.minHeight = 52,
    this.highlight = false,
    this.selected = false,
  });

  final Color color;
  final Widget title;
  final List<(double, Widget)> cells;
  final VoidCallback onTap;
  final String? semanticLabel;
  final double minHeight;
  final bool highlight;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, s) => Container(
        constraints: BoxConstraints(minHeight: minHeight),
        decoration: BoxDecoration(
          color: selected
              ? c.accentTint
              : s.active
              ? c.surface2
              : (highlight ? c.accent.withValues(alpha: 0.07) : Colors.transparent),
          border: Border(bottom: BorderSide(color: c.borderSoft)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Align(alignment: AlignmentDirectional.centerStart, child: title),
                ),
              ),
              for (final (width, cell) in cells)
                Container(
                  width: width,
                  decoration: BoxDecoration(
                    border: BorderDirectional(start: BorderSide(color: c.borderSoft)),
                  ),
                  child: cell,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Katakchani to'liq egallaydigan rangli holat; [onTap] bo'lsa bosib o'zgartiriladi.
class StatusCell extends StatelessWidget {
  const StatusCell({
    super.key,
    required this.label,
    required this.color,
    this.onTap,
    this.tooltip,
    this.pill = false,
    this.leading,
    this.iconOnly = false,
    this.soft = false,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool pill;
  final Widget? leading;
  final bool iconOnly;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    if (soft) return _soft(context);
    final caption = Text(
      label,
      maxLines: pill ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: (pill ? AppText.micro : AppText.small).copyWith(fontWeight: FontWeight.w600, color: AppColors.white),
    );
    final text = iconOnly && leading != null
        ? leading!
        : leading == null
        ? caption
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading!,
              SizedBox(width: pill ? 4 : 6),
              Flexible(child: caption),
            ],
          );
    final Widget cell = pill
        ? Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(color: color, borderRadius: AppRadius.all(14)),
              child: text,
            ),
          )
        : Container(color: color, alignment: Alignment.center, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: text);
    if (onTap == null) return iconOnly ? Semantics(label: label, child: cell) : cell;
    return Pressable(onTap: onTap, semanticLabel: label, tooltip: tooltip, builder: (context, _) => cell);
  }
}

extension on StatusCell {
  Widget _soft(BuildContext context) {
    final c = context.colors;
    final tone = Color.lerp(color, c.text, 0.3)!;
    final chip = Container(
      height: 28,
      constraints: const BoxConstraints(minWidth: 34),
      padding: EdgeInsets.symmetric(horizontal: iconOnly ? 0 : 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: AppRadius.all(14)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ?leading,
          if (!iconOnly) ...[
            if (leading != null) const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: tone),
              ),
            ),
            if (onTap != null) ...[const SizedBox(width: 4), AppIcon(AppIcons.chevronDown, size: 12, strokeWidth: 2, color: tone)],
          ],
        ],
      ),
    );
    final cell = Center(
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: chip),
    );
    if (onTap == null) return iconOnly ? Semantics(label: label, child: cell) : cell;
    return Pressable(onTap: onTap, semanticLabel: label, tooltip: tooltip, builder: (context, _) => cell);
  }
}

class BoardText extends StatelessWidget {
  const BoardText(this.text, {super.key, this.color, this.weight});

  final String text;
  final Color? color;
  final FontWeight? weight;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Center(
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AppText.caption.copyWith(color: color ?? context.colors.textSecondary, fontWeight: weight),
      ),
    ),
  );
}

class BoardSkeleton extends StatelessWidget {
  const BoardSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Container(
          width: 140,
          height: 18,
          margin: const EdgeInsetsDirectional.only(end: 200, bottom: 14),
          decoration: BoxDecoration(color: c.surface4, borderRadius: AppRadius.all(6)),
        ),
        for (var i = 0; i < rows; i++)
          Container(
            height: 52,
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(color: c.surface, borderRadius: AppRadius.all(AppRadius.sm)),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: 0.34 + (i % 3) * 0.14,
              child: Container(
                height: 12,
                decoration: BoxDecoration(color: c.surface4, borderRadius: AppRadius.all(6)),
              ),
            ),
          ),
      ],
    );
  }
}
