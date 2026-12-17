import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format/formatters.dart';
import '../icons/app_icon.dart';
import '../theme/app_theme.dart';
import '../layout/toolbar_density.dart';
import '../theme/app_tokens.dart';

enum AppFieldSize {
  md(44),
  lg(52),
  xl(54);

  const AppFieldSize(this.height);

  final double height;
}

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.icon,
    this.suffixText,
    this.trailing,
    this.size = AppFieldSize.md,
    this.invalid = false,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.background,
    this.fontSize = 16,
    this.fontWeight,
    this.maxLines = 1,
    this.padding,
    this.readOnly = false,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.obscureText = false,
  });

  AppTextField.number({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.icon,
    this.suffixText,
    this.trailing,
    this.size = AppFieldSize.md,
    this.invalid = false,
    this.textInputAction = TextInputAction.done,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.background,
    this.fontSize = 16,
    this.fontWeight,
    this.padding,
    this.readOnly = false,
    int decimals = 2,
  }) : keyboardType = TextInputType.numberWithOptions(decimal: decimals > 0),
       inputFormatters = [NumberInputFormatter(decimals: decimals)],
       maxLines = 1,
       textCapitalization = TextCapitalization.none,
       autocorrect = true,
       obscureText = false;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final AppIcons? icon;
  final String? suffixText;
  final Widget? trailing;
  final AppFieldSize size;
  final bool invalid;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final Color? background;
  final double fontSize;
  final FontWeight? fontWeight;
  final int maxLines;
  final EdgeInsetsGeometry? padding;
  final bool readOnly;

  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool obscureText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(covariant AppTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final focused = _focus.hasFocus;
    final ring = widget.invalid ? c.danger : (focused ? c.accent : c.border);
    final multiline = widget.maxLines > 1;
    final density = multiline ? null : ToolbarDensity.of(context);

    final field = AnimatedContainer(
      duration: AppDurations.fast,
      height: multiline ? null : (density?.height ?? widget.size.height),
      padding: widget.padding ?? EdgeInsets.symmetric(horizontal: 14, vertical: multiline ? 10 : 0),
      decoration: BoxDecoration(
        color: widget.background ?? c.surface2,
        borderRadius: AppRadius.all(density == null ? AppRadius.lg : ToolbarDensity.radius),
        border: Border.all(color: ring, width: density == null ? 1.5 : 1, strokeAlign: BorderSide.strokeAlignOutside),
      ),
      child: Row(
        crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[AppIcon(widget.icon!, size: 18, strokeWidth: 1.8, color: c.textFaint), const SizedBox(width: 10)],
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              readOnly: widget.readOnly,
              keyboardType: widget.keyboardType,
              textCapitalization: widget.textCapitalization,
              autocorrect: widget.autocorrect,
              obscureText: widget.obscureText,
              inputFormatters: widget.inputFormatters,
              textInputAction: widget.textInputAction,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              maxLines: widget.maxLines,
              minLines: multiline ? widget.maxLines : null,
              cursorColor: c.accent,
              style: AppText.bodyLg.copyWith(fontSize: widget.fontSize, fontWeight: widget.fontWeight, color: c.text),
              decoration: InputDecoration.collapsed(
                hintText: widget.hint,
                hintStyle: AppText.bodyLg.copyWith(fontSize: widget.fontSize, color: c.textFaint),
              ),
            ),
          ),
          if (widget.suffixText != null && widget.suffixText!.isNotEmpty) ...[
            const SizedBox(width: 10),
            Text(
              widget.suffixText!,
              style: AppText.caption.copyWith(fontWeight: FontWeight.w500, color: c.textDim),
            ),
          ],
          if (widget.trailing != null) ...[const SizedBox(width: 8), widget.trailing!],
        ],
      ),
    );
    return GestureDetector(
      onTap: _focus.requestFocus,
      behavior: HitTestBehavior.opaque,
      child: density == null ? field : TapArea(child: field),
    );
  }
}

class AppFormField extends StatelessWidget {
  const AppFormField({super.key, required this.label, required this.child, this.error, this.hint, this.required = false});

  final String label;
  final Widget child;
  final String? error;
  final String? hint;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final message = error ?? hint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: c.dangerText),
                ),
            ],
          ),
          style: AppText.caption.copyWith(fontWeight: FontWeight.w500, color: c.textMuted),
        ),
        const SizedBox(height: 7),
        child,
        if (message != null && message.isNotEmpty) ...[
          const SizedBox(height: 7),
          Text(message, style: AppText.small.copyWith(color: error != null ? c.dangerText : c.textFaint, height: 1.45)),
        ],
      ],
    );
  }
}
