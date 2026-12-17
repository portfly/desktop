import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/error_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../l10n/l10n.dart';

mixin SheetForm<T extends StatefulWidget> on State<T> {
  ApiException? error;
  bool busy = false;

  Future<bool> submit(Future<void> Function() call) async {
    setState(() {
      busy = true;
      error = null;
    });
    final ok = await runAction(context, () async {
      try {
        await call();
      } on ApiException catch (e) {
        if (mounted) error = e;
        rethrow;
      }
    });
    if (mounted) setState(() => busy = false);
    return ok;
  }

  String? fieldError(String name) => error?.fields[name];

  String? generalError(Set<String> shownFields) {
    final e = error;
    if (e == null || e.fields.keys.any(shownFields.contains)) return null;
    return errorText(context.l10n, e);
  }
}

class SheetError extends StatelessWidget {
  const SheetError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.dangerTint, borderRadius: AppRadius.all(AppRadius.md)),
      child: Text(text, style: AppText.caption.copyWith(color: c.dangerText)),
    );
  }
}

class SheetNote extends StatelessWidget {
  const SheetNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.caption.copyWith(color: context.colors.textMuted, height: 1.5));
}
