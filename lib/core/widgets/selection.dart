import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../layout/toolbar_density.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

@immutable
class ChoiceOption<T> {
  const ChoiceOption({required this.value, required this.label, this.icon, this.leading, this.tooltip, this.count});

  final T value;
  final String label;
  final AppIcons? icon;
  final Widget? leading;
  final String? tooltip;
  final int? count;
}

enum SegmentedStyle { tinted, raised }

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.style = SegmentedStyle.tinted,
    this.iconOnly = false,
    this.expand = false,
    this.height = 42,
  });

  final List<ChoiceOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final SegmentedStyle style;
  final bool iconOnly;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final raised = style == SegmentedStyle.raised;
    final density = ToolbarDensity.of(context);
    if (density != null) return _compact(context, density, raised);
    final items = [
      for (final o in options)
        _Segment(option: o, active: o.value == value, raised: raised, iconOnly: iconOnly, height: height, onTap: () => onChanged(o.value)),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: raised ? c.surface2 : c.surface, borderRadius: AppRadius.all(AppRadius.lg)),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[if (i > 0) SizedBox(width: raised ? 4 : 2), expand ? Expanded(child: items[i]) : items[i]],
        ],
      ),
    );
  }

  Widget _compact(BuildContext context, ToolbarDensity density, bool raised) {
    const pad = 2.0;
    final c = context.colors;
    final inset = (kTouchTarget - density.height) / 2;
    final items = [
      for (final o in options)
        _Segment(option: o, active: o.value == value, raised: raised, iconOnly: iconOnly, height: density.height - pad * 2, onTap: () => onChanged(o.value)),
    ];
    return SizedBox(
      height: kTouchTarget,
      child: Stack(
        children: [
          Positioned.fill(
            top: inset,
            bottom: inset,
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(ToolbarDensity.radius)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: pad),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(width: 2), expand ? Expanded(child: items[i]) : items[i]],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({required this.option, required this.active, required this.raised, required this.iconOnly, required this.height, required this.onTap});

  final ChoiceOption<T> option;
  final bool active;
  final bool raised;
  final bool iconOnly;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      selected: active,
      tooltip: option.tooltip ?? (iconOnly ? option.label : null),
      semanticLabel: option.label,
      builder: (context, s) {
        final fg = active ? c.accentSoft : (s.active ? c.text : c.textMuted);
        final compact = ToolbarDensity.of(context) != null;
        final Color bg = active ? (raised && !compact ? c.surface : c.accentTint) : Colors.transparent;
        final h = compact ? height : context.tap(height);
        final box = AnimatedContainer(
          duration: AppDurations.fast,
          height: h,
          width: iconOnly ? h : null,
          padding: EdgeInsets.symmetric(horizontal: iconOnly ? 0 : (compact ? 10 : 12)),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.all(compact ? ToolbarDensity.radius - 2 : (raised ? AppRadius.md : AppRadius.sm)),
            boxShadow: active && raised ? const [BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1))] : null,
          ),
          child: _FitRow(
            mainAxisAlignment: MainAxisAlignment.center,
            leading: [
              if (option.icon != null) AppIcon(option.icon!, size: 16, strokeWidth: 1.9, color: fg),
              if (!iconOnly && option.icon != null) SizedBox(width: raised ? 8 : 6),
            ],
            label: iconOnly ? null : option.label,
            style: AppText.caption.copyWith(
              fontSize: raised && !compact ? 14 : 13,
              fontWeight: compact ? FontWeight.w500 : FontWeight.w600,
              color: fg,
              height: 1,
            ),
          ),
        );
        return compact ? TapArea(child: box) : box;
      },
    );
  }
}

class ChipGroup<T> extends StatelessWidget {
  const ChipGroup({super.key, required this.options, required this.value, required this.onChanged, this.scrollable = false, this.label});

  final List<ChoiceOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool scrollable;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final chips = [for (final o in options) _Chip(option: o, active: o.value == value, onTap: () => onChanged(o.value))];
    final Widget body = scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < chips.length; i++) ...[if (i > 0) const SizedBox(width: 6), chips[i]],
              ],
            ),
          )
        : Wrap(spacing: 6, runSpacing: 6, children: chips);
    return Semantics(container: true, label: label, child: body);
  }
}

class _Chip<T> extends StatelessWidget {
  const _Chip({required this.option, required this.active, required this.onTap});

  final ChoiceOption<T> option;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      selected: active,
      builder: (context, s) {
        final fg = active ? c.accentSoft : (s.active ? c.text : c.textMuted);
        final Color bg = active ? c.accentTint : (s.active ? c.surface : Colors.transparent);
        final density = ToolbarDensity.of(context);
        final box = AnimatedContainer(
          duration: AppDurations.fast,
          height: density?.height ?? context.tap(36),
          padding: EdgeInsets.symmetric(horizontal: density == null ? 14 : 10),
          decoration: BoxDecoration(color: bg, borderRadius: AppRadius.all(density == null ? 18 : ToolbarDensity.radius)),
          child: _FitRow(
            leading: [
              if (option.leading != null) ...[
                option.leading!,
                const SizedBox(width: 6),
              ] else if (option.icon != null) ...[
                AppIcon(option.icon!, size: 15, strokeWidth: 1.8, color: fg),
                const SizedBox(width: 6),
              ],
            ],
            label: option.label,
            style: (density == null ? AppText.body : AppText.caption).copyWith(fontWeight: FontWeight.w500, color: fg, height: 1),
            trailing: [
              if (option.count != null) ...[
                const SizedBox(width: 6),
                Text('${option.count}', style: AppText.small.copyWith(color: fg.withValues(alpha: 0.75), height: 1)),
              ],
            ],
          ),
        );
        return density == null ? box : TapArea(child: box);
      },
    );
  }
}

class PresetButton extends StatelessWidget {
  const PresetButton({super.key, required this.label, required this.onTap, this.active = false, this.icon, this.tooltip});

  final String label;
  final VoidCallback onTap;
  final bool active;
  final AppIcons? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      selected: active,
      tooltip: tooltip,
      builder: (context, s) {
        final on = active || s.active;
        final fg = on ? c.accentSoft : c.textSecondary;
        return AnimatedContainer(
          duration: AppDurations.fast,
          height: context.tap(34),
          constraints: const BoxConstraints(minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: on ? c.accentTint : c.surface2, borderRadius: AppRadius.all(AppRadius.sm)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[AppIcon(icon!, size: 14, strokeWidth: 2, color: fg), const SizedBox(width: 6)],
              Text(
                label,
                style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: fg, height: 1),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SelectTile extends StatelessWidget {
  const SelectTile({
    super.key,
    required this.title,
    this.hint,
    this.icon,
    this.trailing,
    this.selected = false,
    this.onTap,
    this.enabled = true,
    this.tooltip,
    this.singleLine = false,
  });

  final String title;
  final String? hint;
  final AppIcons? icon;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;
  final String? tooltip;

  /// Title and hint stay on one line each (ellipsis): for narrow tiles laid out two per row.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Pressable(
        onTap: enabled ? onTap : null,
        selected: selected,
        tooltip: tooltip,
        semanticLabel: title,
        builder: (context, s) => AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? c.accentTint : (s.active ? c.surface3 : c.surface2),
            borderRadius: AppRadius.all(AppRadius.lg),
            border: Border.all(color: selected ? c.accent : Colors.transparent, width: 1.5),
          ),
          child: Row(
            children: [
              if (icon != null) ...[AppIcon(icon!, size: 18, strokeWidth: 1.8, color: selected ? c.accentSoft : c.textMuted), const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: singleLine ? 1 : null,
                      overflow: singleLine ? TextOverflow.ellipsis : null,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                    ),
                    if (hint != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        hint!,
                        maxLines: singleLine ? 1 : null,
                        overflow: singleLine ? TextOverflow.ellipsis : null,
                        style: AppText.small.copyWith(color: c.textDim, height: 1.45),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, this.onChanged, this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Pressable(
        onTap: enabled ? () => onChanged!(!value) : null,
        selected: value,
        semanticLabel: label,
        builder: (context, s) => SizedBox(
          width: context.tap(40, 52),
          height: context.tap(24),
          child: Center(
            child: AnimatedContainer(
              duration: AppDurations.fast,
              width: 40,
              height: 24,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? c.accent : c.surface4,
                borderRadius: AppRadius.all(12),
                boxShadow: s.focused ? [BoxShadow(color: c.accentTint, spreadRadius: 2)] : null,
              ),
              child: AnimatedAlign(
                duration: AppDurations.fast,
                curve: Curves.easeOut,
                alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FitRow extends StatelessWidget {
  const _FitRow({
    required this.label,
    required this.style,
    this.leading = const [],
    this.trailing = const [],
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  final String? label;
  final TextStyle style;
  final List<Widget> leading;
  final List<Widget> trailing;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final text = label == null ? null : Text(label!, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        children: [
          ...leading,
          if (text != null) box.hasBoundedWidth ? Flexible(child: text) : text,
          ...trailing,
        ],
      );
    },
  );
}

/// Toolbar'dagi ochiluvchi tanlash tugmasi: chegarali, belgi, nom va strelka bilan; filtr tanlanganda ajralib turadi.
class SelectButton extends StatelessWidget {
  const SelectButton({super.key, required this.label, required this.onTap, this.leading, this.active = false, this.iconOnly = false, this.maxLabelWidth = 200});

  final String label;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool active;
  final bool iconOnly;
  final double maxLabelWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = active ? c.link : c.textSecondary;
    final density = ToolbarDensity.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      tooltip: iconOnly ? label : null,
      builder: (context, s) {
        final box = AnimatedContainer(
          duration: AppDurations.fast,
          height: density?.height ?? kTouchTarget,
          padding: EdgeInsetsDirectional.fromSTEB(leading == null ? 14 : 10, 0, onTap == null ? 14 : 10, 0),
          decoration: BoxDecoration(
            color: active ? c.accentTint : (density != null ? (s.active ? c.surface2 : null) : (s.active ? c.surface3 : c.surface2)),
            borderRadius: AppRadius.all(density == null ? AppRadius.md : ToolbarDensity.radius),
            border: Border.all(color: active ? c.accent.withValues(alpha: 0.35) : c.border, width: density == null ? 1.5 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?leading,
              if (!iconOnly) ...[
                if (leading != null) const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxLabelWidth),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: fg),
                  ),
                ),
              ],
              if (onTap != null) ...[const SizedBox(width: 6), AppIcon(AppIcons.chevronDown, size: 15, strokeWidth: 2, color: active ? c.link : c.textMuted)],
            ],
          ),
        );
        return density == null ? box : TapArea(child: box);
      },
    );
  }
}
