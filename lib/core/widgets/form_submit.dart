import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../network/api_exception.dart';
import '../network/error_text.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'api_action.dart';

mixin FormSubmit<T extends StatefulWidget> on State<T> {
  Map<String, String> fields = const {};
  String formMessage = '';
  bool busy = false;

  Future<bool> submit(Future<void> Function() action) async {
    setState(() {
      busy = true;
      fields = const {};
      formMessage = '';
    });
    var invalid = false;
    final l10n = context.l10n;
    final ok = await runAction(context, () async {
      try {
        await action();
      } on ApiException catch (e) {
        if (e.code == phoneRequiredCode) rethrow;
        invalid = true;
        fields = e.fields;
        formMessage = e.fields.isEmpty ? errorText(l10n, e) : '';
      }
    });
    if (mounted) setState(() => busy = false);
    return ok && !invalid;
  }

  String? errorFor(String key) => fields[key];

  String? unknownError(Set<String> known) {
    for (final e in fields.entries) {
      if (!known.contains(e.key)) return e.value;
    }
    return null;
  }

  Widget formErrorText(Set<String> known) {
    final text = formMessage.isNotEmpty ? formMessage : unknownError(known);
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(text, style: AppText.small.copyWith(color: context.colors.dangerText, height: 1.45)),
    );
  }
}
