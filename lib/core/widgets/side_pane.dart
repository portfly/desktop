import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons/app_icon.dart';
import '../storage/key_value_store.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

const sidePaneWidth = 420.0;
const sidePaneSplitWidth = 1100.0;
const _minPane = 340.0;
const _maxPane = 760.0;
const _minMain = 520.0;
const _handleWidth = 10.0;
const _widthKey = 'portfly.side_pane.width';

/// Asosiy qism va o'ngdagi panel: tanlangan narsa [panel]da, hech narsa tanlanmasa [idle]da ko'rinadi.
/// Panel chetini sudrab kengligi o'zgartiriladi (ikki marta bosilsa asliga qaytadi), kenglik [store]da saqlanadi.
class SidePaneHost extends StatefulWidget {
  const SidePaneHost({super.key, required this.store, required this.child, required this.onClose, this.onStep, this.panel, this.panelKey, this.idle});

  final KeyValueStore store;
  final Widget child;
  final Widget? panel;
  final Object? panelKey;
  final Widget? idle;
  final VoidCallback onClose;
  final ValueChanged<int>? onStep;

  @override
  State<SidePaneHost> createState() => _SidePaneHostState();
}

mixin _PaneWidth<T extends StatefulWidget> on State<T> {
  KeyValueStore get store;

  late double _width = double.tryParse(store.readString(_widthKey) ?? '') ?? sidePaneWidth;
  bool _active = false;

  double _fit(double width, double total) => width.clamp(_minPane, (total - _minMain).clamp(_minPane, _maxPane));

  void _save(double total) {
    setState(() => _active = false);
    store.writeString(_widthKey, _fit(_width, total).round().toString());
  }

  Widget _handle(double total) => PositionedDirectional(
    start: 0,
    top: 0,
    bottom: 0,
    width: _handleWidth,
    child: _ResizeHandle(
      active: _active,
      onActive: (v) => setState(() => _active = v),
      onDrag: (dx) {
        final rtl = Directionality.of(context) == TextDirection.rtl;
        setState(() => _width = _fit(_width + (rtl ? dx : -dx), total));
      },
      onEnd: () => _save(total),
      onReset: () {
        _width = sidePaneWidth;
        _save(total);
      },
    ),
  );
}

class _SidePaneHostState extends State<SidePaneHost> with _PaneWidth {
  final _focus = FocusNode(skipTraversal: true);

  @override
  KeyValueStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    if (widget.panel != null) _focus.requestFocus();
  }

  @override
  void didUpdateWidget(SidePaneHost old) {
    super.didUpdateWidget(old);
    if (widget.panel != null && old.panelKey != widget.panelKey) _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _when(VoidCallback action) {
    if (widget.panel != null) action();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.panel ?? widget.idle;
    final step = widget.onStep;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => _when(widget.onClose),
        if (step != null) ...{
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => _when(() => step(-1)),
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => _when(() => step(1)),
        },
      },
      child: Focus(
        focusNode: _focus,
        child: LayoutBuilder(
          builder: (context, box) {
            final total = box.maxWidth;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: widget.child),
                if (side != null)
                  SizedBox(
                    width: _fit(_width, total),
                    child: Stack(
                      children: [
                        Positioned.fill(child: side),
                        _handle(total),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// O'ngdan chiqadigan panel: asosiy qismni surmaydi, qolgan joy qoraytiriladi; kenglik [SidePaneHost] bilan umumiy.
Future<T?> showSidePanel<T>(BuildContext context, {required KeyValueStore store, required WidgetBuilder builder}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: context.colors.overlay,
    transitionDuration: AppDurations.medium,
    pageBuilder: (_, animation, _) => _SideSheet(
      store: store,
      animation: animation,
      child: Builder(builder: builder),
    ),
    transitionBuilder: (_, _, _, child) => child,
  );
}

class _SideSheet extends StatefulWidget {
  const _SideSheet({required this.store, required this.animation, required this.child});

  final KeyValueStore store;
  final Animation<double> animation;
  final Widget child;

  @override
  State<_SideSheet> createState() => _SideSheetState();
}

class _SideSheetState extends State<_SideSheet> with _PaneWidth {
  late final _slide = CurvedAnimation(parent: widget.animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

  @override
  KeyValueStore get store => widget.store;

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = MediaQuery.sizeOf(context).width;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: SlideTransition(
        position: Tween(begin: Offset(rtl ? -1 : 1, 0), end: Offset.zero).animate(_slide),
        child: SizedBox(
          width: _fit(_width, total),
          height: double.infinity,
          child: Material(
            type: MaterialType.transparency,
            child: DecoratedBox(
              decoration: BoxDecoration(boxShadow: [BoxShadow(color: context.colors.shadow, blurRadius: 48)]),
              child: Stack(
                children: [
                  Positioned.fill(child: widget.child),
                  _handle(total),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResizeHandle extends StatelessWidget {
  const _ResizeHandle({required this.active, required this.onActive, required this.onDrag, required this.onEnd, required this.onReset});

  final bool active;
  final ValueChanged<bool> onActive;
  final ValueChanged<double> onDrag;
  final VoidCallback onEnd;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => onActive(true),
      onExit: (_) => onActive(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => onActive(true),
        onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
        onHorizontalDragEnd: (_) => onEnd(),
        onHorizontalDragCancel: onEnd,
        onDoubleTap: onReset,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedContainer(duration: AppDurations.fast, width: active ? 3 : 0, color: context.colors.accent),
        ),
      ),
    );
  }
}

/// O'ng panel qobig'i: ixtiyoriy sarlavha va aylanadigan tana.
class SidePane extends StatelessWidget {
  const SidePane({super.key, required this.child, this.header});

  final Widget? header;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: BorderDirectional(start: BorderSide(color: c.borderSoft)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?header,
          Expanded(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }
}

/// Panel mazmunini tor ekranda ro'yxat ostida karta qilib ko'rsatadi.
class PaneCard extends StatelessWidget {
  const PaneCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.lg),
        border: Border.all(color: c.border),
      ),
      child: child,
    );
  }
}

class PaneHeader extends StatelessWidget {
  const PaneHeader({super.key, required this.title, this.actions = const [], this.divider = true});

  final Widget title;
  final List<Widget> actions;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: EdgeInsetsDirectional.fromSTEB(20, 8, actions.isEmpty ? 20 : 8, 8),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: context.colors.borderSoft)) : null,
      ),
      child: Row(
        children: [
          Expanded(child: title),
          ...actions,
        ],
      ),
    );
  }
}

class PaneTitle extends StatelessWidget {
  const PaneTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppText.title.copyWith(color: context.colors.textStrong),
  );
}

class PaneSection extends StatelessWidget {
  const PaneSection({super.key, required this.children, this.label, this.trailing, this.gap = 10});

  final String? label;
  final Widget? trailing;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSoft)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    label!.toUpperCase(),
                    style: AppText.small.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6, color: c.textSecondary),
                  ),
                ),
                ?trailing,
              ],
            ),
            SizedBox(height: gap),
          ],
          ...children,
        ],
      ),
    );
  }
}

/// Paneldagi bosiladigan qator; hover foni matndan chetga chiqib turadi, matn bo'lim bilan bir chiziqda qoladi.
class PaneLine extends StatelessWidget {
  const PaneLine({super.key, required this.leading, required this.title, required this.onTap, this.subtitle, this.trailing});

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  static const _bleed = 10.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: title,
      builder: (context, s) => Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: -_bleed,
            end: -_bleed,
            top: 0,
            bottom: 0,
            child: AnimatedContainer(
              duration: AppDurations.fast,
              decoration: BoxDecoration(color: s.active ? c.surface2 : Colors.transparent, borderRadius: AppRadius.all(AppRadius.md)),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.small.copyWith(color: c.textMuted),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaneTip extends StatelessWidget {
  const PaneTip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      color: c.surface2,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Text(text, style: AppText.caption.copyWith(color: c.textSecondary)),
    );
  }
}

class PaneHint extends StatelessWidget {
  const PaneHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.caption.copyWith(color: context.colors.textSecondary));
}

class PaneBar extends StatelessWidget {
  const PaneBar({super.key, required this.value, required this.color, this.height = 6});

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.all(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: context.colors.surface4),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value.clamp(0, 1).toDouble(),
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class PaneBarRow extends StatelessWidget {
  const PaneBarRow({
    super.key,
    required this.name,
    required this.value,
    required this.color,
    required this.trailing,
    this.nameWidth = 96,
    this.trailingWidth = 24,
  });

  final Widget name;
  final double nameWidth;
  final double value;
  final Color color;
  final String trailing;
  final double trailingWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Row(
        children: [
          SizedBox(width: nameWidth, child: name),
          const SizedBox(width: 10),
          Expanded(
            child: PaneBar(value: value, color: color),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: trailingWidth,
            child: Text(
              trailing,
              textAlign: TextAlign.end,
              style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: context.colors.textStrong),
            ),
          ),
        ],
      ),
    );
  }
}

class PaneStat {
  const PaneStat({required this.value, required this.label, this.icon, this.color, this.onTap});

  final String value;
  final String label;
  final AppIcons? icon;
  final Color? color;
  final VoidCallback? onTap;
}

class PaneStatGrid extends StatelessWidget {
  const PaneStatGrid({super.key, required this.stats, this.columns = 2});

  final List<PaneStat> stats;
  final int columns;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final stat in stats)
              SizedBox(
                width: width,
                child: _StatCell(stat: stat),
              ),
          ],
        );
      },
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat});

  final PaneStat stat;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget cell(bool hover) => AnimatedContainer(
      duration: AppDurations.fast,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: hover ? c.surface : c.surface2,
        borderRadius: AppRadius.all(AppRadius.md),
        border: Border.all(color: hover ? c.accent.withValues(alpha: 0.35) : c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stat.value, style: AppText.h2.copyWith(height: 1, color: c.textStrong)),
                const SizedBox(height: 6),
                Text(
                  stat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (stat.icon != null) AppIcon(stat.icon!, size: 15, strokeWidth: 2, color: stat.color ?? c.textMuted),
        ],
      ),
    );
    final onTap = stat.onTap;
    if (onTap == null) return Semantics(label: '${stat.label} ${stat.value}', child: cell(false));
    return Pressable(onTap: onTap, semanticLabel: '${stat.label} ${stat.value}', builder: (context, s) => cell(s.active));
  }
}

class PaneFact extends StatelessWidget {
  const PaneFact({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 32),
      child: Row(
        children: [
          Text(label, style: AppText.caption.copyWith(color: c.textSecondary)),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: DefaultTextStyle.merge(
                style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                textAlign: TextAlign.end,
                child: value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
