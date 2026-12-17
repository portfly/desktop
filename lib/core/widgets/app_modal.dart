import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'app_icon_button.dart';

enum ModalSize {
  sm(420),
  md(560),
  lg(880);

  const ModalSize(this.maxWidth);

  final double maxWidth;
}

enum ModalPlacement { center, side }

enum _Presentation { sheet, dialog, side }

Future<T?> showAppModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  ModalSize size = ModalSize.md,
  ModalPlacement placement = ModalPlacement.center,
  bool dismissible = true,
}) {
  final c = context.colors;
  final width = MediaQuery.sizeOf(context).width;
  final barrier = _openModals > 0 ? c.overlay.withValues(alpha: 0.22) : c.overlay;
  _openModals++;

  if (width < kSheetBreakpoint) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      barrierColor: barrier,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ModalScope(
        presentation: _Presentation.sheet,
        fullHeight: placement == ModalPlacement.side,
        child: Builder(builder: builder),
      ),
    ).whenComplete(() => _openModals--);
  }

  final side = placement == ModalPlacement.side;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrier,
    transitionDuration: AppDurations.medium,
    pageBuilder: (ctx, _, _) => _ModalScope(
      presentation: side ? _Presentation.side : _Presentation.dialog,
      child: _DialogFrame(
        size: size,
        side: side,
        child: Builder(builder: builder),
      ),
    ),
    transitionBuilder: (ctx, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      final offset = side ? Tween(begin: const Offset(24, 0), end: Offset.zero) : Tween(begin: const Offset(0, 8), end: Offset.zero);
      return FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          child: child,
          builder: (_, child) => Transform.translate(
            offset: offset.evaluate(curved),
            child: side ? child : Transform.scale(scale: 0.97 + 0.03 * curved.value, child: child),
          ),
        ),
      );
    },
  ).whenComplete(() => _openModals--);
}

int _openModals = 0;

class _ModalScope extends InheritedWidget {
  const _ModalScope({required this.presentation, this.fullHeight = false, required super.child});

  final _Presentation presentation;
  final bool fullHeight;

  static _ModalScope? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_ModalScope>();

  @override
  bool updateShouldNotify(_ModalScope old) => old.presentation != presentation || old.fullHeight != fullHeight;
}

class _DialogFrame extends StatelessWidget {
  const _DialogFrame({required this.size, required this.side, required this.child});

  final ModalSize size;
  final bool side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const r = Radius.circular(AppRadius.xxxl);
    final panel = Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: BoxConstraints(maxWidth: size.maxWidth),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: side ? const BorderRadiusDirectional.horizontal(start: r).resolve(Directionality.of(context)) : const BorderRadius.all(r),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 64, offset: const Offset(0, 24))],
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
    if (side) {
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: SizedBox(height: double.infinity, child: panel),
      );
    }
    return SafeArea(
      child: Center(
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24), child: panel),
      ),
    );
  }
}

class AppModal extends StatelessWidget {
  const AppModal({super.key, this.title, this.subtitle, required this.child, this.footer, this.flush = false, this.showClose = true, this.scrollable = true});

  final String? title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;

  final bool flush;
  final bool showClose;

  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final scope = _ModalScope.of(context);
    final presentation = scope?.presentation ?? _Presentation.dialog;
    final sheet = presentation == _Presentation.sheet;
    final fill = presentation == _Presentation.side || (sheet && (scope?.fullHeight ?? false));
    final hPad = sheet ? 18.0 : 24.0;

    final header = title == null
        ? null
        : Padding(
            padding: EdgeInsets.fromLTRB(hPad, sheet ? 6 : 22, hPad - 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title!, style: AppText.h3.copyWith(color: c.text)),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(subtitle!, style: AppText.caption.copyWith(color: c.textMuted)),
                      ],
                    ],
                  ),
                ),
                if (showClose)
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: AppIconButton(
                      icon: AppIcons.x,
                      label: MaterialLocalizations.of(context).closeButtonLabel,
                      size: 36,
                      iconSize: 18,
                      round: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
              ],
            ),
          );

    final bodyPadding = flush ? const EdgeInsets.only(top: 16) : EdgeInsets.fromLTRB(hPad, sheet ? 16 : 20, hPad, sheet ? 20 : 24);
    final body = scrollable ? SingleChildScrollView(padding: bodyPadding, child: child) : Padding(padding: bodyPadding, child: child);

    final column = Column(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sheet) const _Grabber(),
        ?header,
        if (fill) Expanded(child: body) else Flexible(child: body),
        if (footer != null)
          Container(
            padding: EdgeInsets.fromLTRB(hPad, 14, hPad, sheet ? 14 : 20),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.borderSoft)),
            ),
            child: SafeArea(top: false, child: footer!),
          ),
      ],
    );

    if (!sheet) return column;

    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
        height: fill ? media.size.height * 0.92 : null,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxxl)),
        ),
        clipBehavior: Clip.antiAlias,
        child: column,
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.only(top: 8, bottom: 6),
      width: 36,
      height: 4,
      decoration: BoxDecoration(color: context.colors.surface4, borderRadius: AppRadius.all(2)),
    ),
  );
}

class ModalActions extends StatelessWidget {
  const ModalActions({super.key, required this.children, this.leading});

  final List<Widget> children;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < kSheetBreakpoint;
    if (compact) {
      return Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            if (i == children.length - 1) Expanded(child: children[i]) else children[i],
          ],
        ],
      );
    }
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)],
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 10), Flexible(child: children[i])],
            ],
          ),
        ),
      ],
    );
  }
}
