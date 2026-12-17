import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/l10n.dart';
import '../data/settings_api.dart';
import 'sheet_form.dart';

Future<bool> showPasswordSheet(BuildContext context, SettingsApi api) async =>
    await showAppModal<bool>(
      context,
      size: ModalSize.sm,
      builder: (_) => _PasswordSheet(api: api),
    ) ??
    false;

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet({required this.api});

  final SettingsApi api;

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> with SheetForm {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (busy) return;
    final ok = await submit(() => widget.api.changePassword(current: _current.text, password: _password.text, repeat: _repeat.text));
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  Widget _field(String label, TextEditingController controller, String errorKey, {bool last = false}) => AppFormField(
    label: label,
    error: fieldError(errorKey),
    child: AppTextField(
      controller: controller,
      obscureText: true,
      autocorrect: false,
      invalid: fieldError(errorKey) != null,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onSubmitted: last ? (_) => _submit() : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppModal(
      title: l10n.changePassword,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.of(context).pop(false)),
          AppButton.primary(label: l10n.changePassword, loading: busy, onPressed: _submit),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(l10n.settingsCurrentPassword, _current, 'old_password'),
          const SizedBox(height: 14),
          _field(l10n.newPassword, _password, 'password'),
          const SizedBox(height: 14),
          _field(l10n.passwordRepeat, _repeat, 'password2', last: true),
          const SizedBox(height: 12),
          SheetNote(l10n.settingsOtherDevicesSignedOut),
          SheetError(generalError({'old_password', 'password', 'password2'})),
        ],
      ),
    );
  }
}
