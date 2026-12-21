import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/layout/toolbar_density.dart';
import '../../core/platform/window_controls.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import '../app_services.dart';

enum CaptionStyle { none, macos, custom }

const double kHeaderHeight = 44;

const double kMacWindowButtonsWidth = 72;

const double kCaptionButtonWidth = 46;

const double _fullscreenTrim = 8;
const double _fullscreenMinHeight = 36;

WindowControls? windowControlsOf(BuildContext context) => context.getInheritedWidgetOfExactType<AppServicesScope>()?.services.window.controls;

CaptionStyle captionStyleOf(WindowControls? controls) {
  if (kIsWeb || controls == null) return CaptionStyle.none;
  return switch (defaultTargetPlatform) {
    TargetPlatform.macOS => CaptionStyle.macos,
    TargetPlatform.windows || TargetPlatform.linux => CaptionStyle.custom,
    _ => CaptionStyle.none,
  };
}

class WindowCaption extends StatelessWidget {
  const WindowCaption({super.key, this.height = 40, this.padding = 0, this.start, this.child});

  final double height;

  final double padding;
  final double? start;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final controls = windowControlsOf(context);
    final style = captionStyleOf(controls);
    if (style == CaptionStyle.none) {
      if (child == null) return const SizedBox.shrink();
      return Container(
        height: height,
        padding: EdgeInsetsDirectional.only(start: start ?? padding, end: padding),
        child: ToolbarDensity(height: ToolbarDensity.regular, child: child!),
      );
    }
    return ListenableBuilder(
      listenable: controls!,
      builder: (context, _) {
        final full = controls.fullscreen;
        if (child == null && full) return const SizedBox.shrink();
        final buttons = style == CaptionStyle.custom && !full;
        final mac = style == CaptionStyle.macos && !full;
        return AnimatedContainer(
          duration: AppDurations.fast,
          height: full ? (height - _fullscreenTrim).clamp(_fullscreenMinHeight, height) : height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!full) WindowDragArea(controls: controls),
              Row(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: mac ? kMacWindowButtonsWidth : start ?? padding),
                  Expanded(
                    child: child == null
                        ? const SizedBox.shrink()
                        : ToolbarDensity(height: full ? ToolbarDensity.fullscreen : ToolbarDensity.regular, child: child!),
                  ),
                  SizedBox(width: buttons ? 8 : padding),
                  if (buttons) WindowButtons(controls: controls),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class WindowDragArea extends StatelessWidget {
  const WindowDragArea({super.key, required this.controls, this.child});

  final WindowControls controls;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onPanStart: (_) => controls.startDragging(),
    onDoubleTap: controls.toggleMaximize,
    onSecondaryTap: controls.showSystemMenu,
    child: child ?? const SizedBox.expand(),
  );
}

class WindowButtons extends StatelessWidget {
  const WindowButtons({super.key, required this.controls});

  final WindowControls controls;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maximized = controls.maximized;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CaptionButton(glyph: _Glyph.minimize, tooltip: l10n.minimize, onTap: controls.minimize),
        _CaptionButton(
          glyph: maximized ? _Glyph.restore : _Glyph.maximize,
          tooltip: maximized ? l10n.restoreDown : l10n.maximize,
          onTap: controls.toggleMaximize,
        ),
        _CaptionButton(glyph: _Glyph.close, tooltip: l10n.close, onTap: controls.close, close: true),
      ],
    );
  }
}

enum _Glyph { minimize, maximize, restore, close }

class _CaptionButton extends StatefulWidget {
  const _CaptionButton({required this.glyph, required this.tooltip, required this.onTap, this.close = false});

  final _Glyph glyph;
  final String tooltip;
  final VoidCallback onTap;
  final bool close;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = switch ((widget.close, _hovered || _pressed)) {
      (true, true) => (_pressed ? c.danger.withValues(alpha: 0.82) : c.danger, AppColors.white),
      (false, true) => (_pressed ? c.surface3 : c.surface2, c.text),
      (_, false) => (Colors.transparent, c.textMuted),
    };
    return Tooltip(
      message: widget.tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = _pressed = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: AppDurations.fast,
              width: kCaptionButtonWidth,
              color: bg,
              alignment: Alignment.center,
              child: CustomPaint(size: const Size.square(16), painter: _GlyphPainter(widget.glyph, fg)),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final _Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..isAntiAlias = true;
    switch (glyph) {
      case _Glyph.minimize:
        canvas.drawLine(const Offset(3, 8.5), const Offset(13, 8.5), paint);
      case _Glyph.maximize:
        canvas.drawRRect(RRect.fromLTRBR(3.5, 3.5, 12.5, 12.5, const Radius.circular(1.5)), paint);
      case _Glyph.restore:
        canvas.drawRRect(RRect.fromLTRBR(3.5, 5.5, 10.5, 12.5, const Radius.circular(1.2)), paint);
        canvas.drawPath(
          Path()
            ..moveTo(5.5, 5.5)
            ..lineTo(5.5, 4.7)
            ..arcToPoint(const Offset(6.7, 3.5), radius: const Radius.circular(1.2))
            ..lineTo(11.3, 3.5)
            ..arcToPoint(const Offset(12.5, 4.7), radius: const Radius.circular(1.2))
            ..lineTo(12.5, 9.3)
            ..arcToPoint(const Offset(11.3, 10.5), radius: const Radius.circular(1.2))
            ..lineTo(10.5, 10.5),
          paint,
        );
      case _Glyph.close:
        canvas.drawLine(const Offset(3.5, 3.5), const Offset(12.5, 12.5), paint);
        canvas.drawLine(const Offset(12.5, 3.5), const Offset(3.5, 12.5), paint);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.glyph != glyph || old.color != color;
}

class WindowResizeFrame extends StatelessWidget {
  const WindowResizeFrame({super.key, required this.child});

  final Widget child;

  static const double _edge = 5;
  static const double _corner = 12;
  static const double radius = 8;

  @override
  Widget build(BuildContext context) {
    final controls = windowControlsOf(context);
    if (kIsWeb || controls == null || defaultTargetPlatform != TargetPlatform.linux) return child;
    return ListenableBuilder(
      listenable: controls,
      child: child,
      builder: (context, child) {
        final active = !controls.maximized && !controls.fullscreen;
        Widget handle(WindowEdge edge, MouseCursor cursor) => MouseRegion(
          cursor: cursor,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onPanStart: (_) => controls.startResizing(edge)),
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(active ? radius : 0), child: child),
            if (active) ...[
              Positioned(left: _corner, right: _corner, top: 0, height: _edge, child: handle(WindowEdge.top, SystemMouseCursors.resizeUp)),
              Positioned(left: _corner, right: _corner, bottom: 0, height: _edge, child: handle(WindowEdge.bottom, SystemMouseCursors.resizeDown)),
              Positioned(top: _corner, bottom: _corner, left: 0, width: _edge, child: handle(WindowEdge.left, SystemMouseCursors.resizeLeft)),
              Positioned(top: _corner, bottom: _corner, right: 0, width: _edge, child: handle(WindowEdge.right, SystemMouseCursors.resizeRight)),
              Positioned(left: 0, top: 0, width: _corner, height: _corner, child: handle(WindowEdge.topLeft, SystemMouseCursors.resizeUpLeft)),
              Positioned(right: 0, top: 0, width: _corner, height: _corner, child: handle(WindowEdge.topRight, SystemMouseCursors.resizeUpRight)),
              Positioned(left: 0, bottom: 0, width: _corner, height: _corner, child: handle(WindowEdge.bottomLeft, SystemMouseCursors.resizeDownLeft)),
              Positioned(right: 0, bottom: 0, width: _corner, height: _corner, child: handle(WindowEdge.bottomRight, SystemMouseCursors.resizeDownRight)),
            ],
          ],
        );
      },
    );
  }
}
