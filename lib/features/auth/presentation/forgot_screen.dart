import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import 'auth_frame.dart';

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});

  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final _login = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();

  String? _reset;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _code.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final api = AppServicesScope.of(context).auth.api;
    final reset = _reset;
    if (reset != null && _password.text != _repeat.text) {
      setState(() => _error = l10n.passwordsDiffer);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (reset == null) {
        final id = await api.startReset(_login.text.trim());
        setState(() => _reset = id);
      } else {
        await api.confirmReset(reset: reset, code: _code.text.trim(), password: _password.text);
        if (!mounted) return;
        showToast(context, l10n.passwordChanged, tone: ToastTone.success);
        context.pop();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.code == 'invalid_auth') _reset = null;
        _error = errorText(l10n, e);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String label, TextEditingController controller, {bool secret = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: AppFormField(
      label: label,
      child: AppTextField(controller: controller, obscureText: secret, autocorrect: false),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final started = _reset != null;
    return AuthFrame(
      title: l10n.resetTitle,
      hint: started ? l10n.resetCodeHint : l10n.resetHint,
      children: [
        AuthError(_error),
        if (!started) _field(l10n.loginField, _login),
        if (started) ...[_field(l10n.code, _code), _field(l10n.newPassword, _password, secret: true), _field(l10n.passwordRepeat, _repeat, secret: true)],
        AppButton.primary(label: started ? l10n.changePassword : l10n.sendCode, block: true, size: AppButtonSize.lg, loading: _busy, onPressed: _submit),
        const SizedBox(height: 8),
        AuthLink(label: l10n.back, onTap: () => context.pop()),
      ],
    );
  }
}
