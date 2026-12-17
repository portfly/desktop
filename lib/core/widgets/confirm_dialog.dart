import 'dart:math';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';
import 'app_modal.dart';
import 'app_text_field.dart';

/// Tasdiqlash oynasi. math — qaytarib bo'lmaydigan amallar uchun: tugma kichik misol to'g'ri yechilgandagina ochiladi.
Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
  required String cancelText,
  bool danger = false,
  bool math = false,
}) async {
  final ok = await showAppModal<bool>(
    context,
    size: ModalSize.sm,
    builder: (ctx) => _Confirm(title: title, message: message, confirmText: confirmText, cancelText: cancelText, danger: danger, math: math),
  );
  return ok ?? false;
}

class _Confirm extends StatefulWidget {
  const _Confirm({required this.title, required this.message, required this.confirmText, required this.cancelText, required this.danger, required this.math});

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final bool danger;
  final bool math;

  @override
  State<_Confirm> createState() => _ConfirmState();
}

class _ConfirmState extends State<_Confirm> {
  static final _random = Random();
  final int _a = 2 + _random.nextInt(8);
  final int _b = 2 + _random.nextInt(8);
  final _answer = TextEditingController();

  bool get _unlocked => !widget.math || int.tryParse(_answer.text.trim()) == _a + _b;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_unlocked) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppModal(
      title: widget.title,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: widget.cancelText, onPressed: () => Navigator.pop(context, false)),
          AppButton(
            label: widget.confirmText,
            variant: widget.danger ? AppButtonVariant.danger : AppButtonVariant.primary,
            autofocus: !widget.math,
            onPressed: _unlocked ? _confirm : null,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.message, style: AppText.body.copyWith(color: c.textBody, height: 1.5)),
          if (widget.math) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: AppRadius.all(AppRadius.md),
                border: Border.all(color: c.borderSoft),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.l10n.confirmSolve('$_a + $_b = ?'), style: AppText.caption.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _answer,
                    hint: context.l10n.confirmAnswer,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _confirm(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
