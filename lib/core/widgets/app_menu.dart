import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

const _gap = 4.0;
const _edge = 8.0;
const _menuWidth = 248.0;

class AppMenuItem<T> {
  const AppMenuItem({required this.value, required this.label, this.icon, this.hint, this.leading, this.danger = false, this.selected = false});

  final T value;
  final String label;
  final AppIcons? icon;
  final String? hint;
  final Widget? leading;
  final bool danger;
  final bool selected;
}

/// Oxirgi bosilgan nuqta: menyu tugma yoki xabar yonida ochilishi uchun (anchor berilmaganda).
Offset? _lastPointer;

/// Ilova ildizida turadi va har bir bosishni eslab qoladi.
class PointerTracker extends StatelessWidget {
  const PointerTracker({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(behavior: HitTestBehavior.translucent, onPointerDown: (e) => _lastPointer = e.position, child: child);
}

Rect anchorOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) return Rect.zero;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Saytdagi dropdown kabi kichik menyu: [anchor] (tugma) tagida yoki [at] / oxirgi bosilgan nuqta yonida ochiladi.
Future<T?> showAppMenu<T>(BuildContext context, {required List<AppMenuItem<T>> items, Rect? anchor, Offset? at, String? title, double width = _menuWidth}) {
  final point = at ?? _lastPointer;
  final size = MediaQuery.sizeOf(context);
  final target = anchor ?? (point == null ? Rect.fromCenter(center: size.center(Offset.zero), width: 0, height: 0) : Rect.fromLTWH(point.dx, point.dy, 0, 0));
  return Navigator.of(context, rootNavigator: true).push(
    _MenuRoute<T>(
      anchor: target,
      direction: Directionality.of(context),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      child: _MenuPanel<T>(items: items, title: title, width: width),
    ),
  );
}

class _MenuRoute<T> extends PopupRoute<T> {
  _MenuRoute({required this.anchor, required this.direction, required this.barrierLabel, required this.child});

  final Rect anchor;
  final TextDirection direction;
  final Widget child;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => AppDurations.fast;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => FocusScope.of(context).nextFocus(),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => FocusScope.of(context).previousFocus(),
      },
      child: Focus(
        autofocus: true,
        child: CustomSingleChildLayout(
          delegate: _MenuLayout(anchor: anchor, direction: direction),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(scale: Tween(begin: 0.97, end: 1.0).animate(curved), alignment: Alignment.topCenter, child: child),
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout({required this.anchor, required this.direction});

  final Rect anchor;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(Size(constraints.maxWidth - _edge * 2, constraints.maxHeight - _edge * 2));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final rtl = direction == TextDirection.rtl;
    var x = rtl ? anchor.right - child.width : anchor.left;
    x = x.clamp(_edge, size.width - child.width - _edge);
    final below = anchor.bottom + _gap;
    final above = anchor.top - _gap - child.height;
    var y = below + child.height <= size.height - _edge || above < _edge ? below : above;
    y = y.clamp(_edge, size.height - child.height - _edge);
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout old) => old.anchor != anchor || old.direction != direction;
}

class _MenuPanel<T> extends StatelessWidget {
  const _MenuPanel({required this.items, required this.title, required this.width});

  final List<AppMenuItem<T>> items;
  final String? title;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: AppRadius.all(AppRadius.md),
          border: Border.all(color: c.border),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: FocusTraversalGroup(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
                    child: Text(
                      title!.toUpperCase(),
                      style: AppText.micro.copyWith(color: c.textMuted, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                    ),
                  ),
                for (final item in items) _MenuRow<T>(item: item),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow<T> extends StatelessWidget {
  const _MenuRow({required this.item});

  final AppMenuItem<T> item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = item.danger ? c.dangerText : c.text;
    return Pressable(
      onTap: () => Navigator.of(context).pop(item.value),
      semanticLabel: item.label,
      selected: item.selected,
      builder: (context, s) => Container(
        constraints: BoxConstraints(minHeight: context.tap(40)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: s.active || s.focused ? c.surface2 : null, borderRadius: AppRadius.all(AppRadius.sm)),
        child: Row(
          children: [
            if (item.leading != null) ...[
              item.leading!,
              const SizedBox(width: 10),
            ] else if (item.icon != null) ...[
              AppIcon(item.icon!, size: 17, strokeWidth: 1.8, color: item.danger ? c.dangerText : c.textMuted),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(color: tone, fontWeight: FontWeight.w500),
                  ),
                  if (item.hint != null)
                    Text(
                      item.hint!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.small.copyWith(color: c.textMuted),
                    ),
                ],
              ),
            ),
            if (item.selected) ...[const SizedBox(width: 8), AppIcon(AppIcons.check, size: 16, strokeWidth: 2, color: c.accent)],
          ],
        ),
      ),
    );
  }
}
