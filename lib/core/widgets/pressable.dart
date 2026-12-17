import 'package:flutter/material.dart';

@immutable
class PressState {
  const PressState({this.hovered = false, this.pressed = false, this.focused = false, this.enabled = true});

  final bool hovered;
  final bool pressed;
  final bool focused;
  final bool enabled;

  bool get active => enabled && (hovered || pressed);
}

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.tooltip,
    this.semanticLabel,
    this.selected,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
  });

  final Widget Function(BuildContext context, PressState state) builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? tooltip;
  final String? semanticLabel;
  final bool? selected;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _set({bool? hovered, bool? pressed, bool? focused}) {
    if (!mounted) return;
    setState(() {
      _hovered = hovered ?? _hovered;
      _pressed = pressed ?? _pressed;
      _focused = focused ?? _focused;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = PressState(hovered: _hovered, pressed: _pressed, focused: _focused, enabled: _enabled);
    Widget child = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _enabled ? (widget.cursor ?? SystemMouseCursors.click) : SystemMouseCursors.basic,
      onShowHoverHighlight: (v) => _set(hovered: v),
      onShowFocusHighlight: (v) => _set(focused: v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onTapDown: _enabled ? (_) => _set(pressed: true) : null,
        onTapUp: _enabled ? (_) => _set(pressed: false) : null,
        onTapCancel: _enabled ? () => _set(pressed: false) : null,
        child: widget.builder(context, state),
      ),
    );

    child = Semantics(button: true, enabled: _enabled, selected: widget.selected, label: widget.semanticLabel, child: child);

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      child = Tooltip(message: widget.tooltip, child: child);
    }
    return child;
  }
}
