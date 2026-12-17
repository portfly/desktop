import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import 'auth_frame.dart';

enum _Step { login, password, verify }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  _Step _step = _Step.login;
  String _auth = '';
  List<String> _methods = const [];
  String _method = 'telegram';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'invalid_auth') _restart();
      setState(() => _error = errorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _restart() {
    _step = _Step.login;
    _auth = '';
    _password.clear();
    _code.clear();
    _methods = const [];
  }

  Future<void> _submit() => _run(() async {
    final auth = AppServicesScope.of(context).auth;
    switch (_step) {
      case _Step.login:
        final login = _login.text.trim();
        if (login.isEmpty) return;
        final id = await auth.api.startLogin(login);
        setState(() {
          _auth = id;
          _step = _Step.password;
        });
      case _Step.password:
        final step = await auth.password(_auth, _password.text);
        if (step.done || !mounted) return;
        setState(() {
          _methods = step.methods;
          _method = step.methods.contains('totp') ? 'totp' : 'telegram';
          _step = _Step.verify;
        });
      case _Step.verify:
        await auth.verify(_auth, _method, _code.text.trim());
    }
  });

  Future<void> _resend() => _run(() async {
    await AppServicesScope.of(context).auth.api.resend(_auth);
    if (mounted) showToast(context, context.l10n.codeSent, tone: ToastTone.success);
  });

  Future<void> _switchMethod(String method) async {
    setState(() {
      _method = method;
      _code.clear();
    });
    if (method == 'telegram') await _resend();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, hint) = switch (_step) {
      _Step.verify => (
        l10n.verifyTitle,
        switch (_method) {
          'totp' => l10n.verifyTotpHint,
          _ => l10n.verifyTelegramHint,
        },
      ),
      _ => (l10n.loginWelcome, l10n.loginHint),
    };
    final options = [
      if (_methods.contains('telegram')) ChoiceOption(value: 'telegram', label: l10n.methodTelegram),
      if (_methods.contains('totp')) ChoiceOption(value: 'totp', label: l10n.methodTotp),
    ];
    return AuthFrame(
      title: title,
      hint: hint,
      children: [
        AuthError(_error),
        if (_step == _Step.login)
          AppFormField(
            label: l10n.loginField,
            child: AppTextField(controller: _login, autofocus: true, autocorrect: false, textInputAction: TextInputAction.next, onSubmitted: (_) => _submit()),
          ),
        if (_step == _Step.password)
          AppFormField(
            label: l10n.password,
            child: AppTextField(controller: _password, autofocus: true, obscureText: true, autocorrect: false, onSubmitted: (_) => _submit()),
          ),
        if (_step == _Step.verify) ...[
          if (options.length > 1) ...[SegmentedControl(options: options, value: _method, expand: true, onChanged: _switchMethod), const SizedBox(height: 14)],
          AppFormField(
            label: l10n.code,
            child: AppTextField(controller: _code, autofocus: true, autocorrect: false, onSubmitted: (_) => _submit()),
          ),
        ],
        const SizedBox(height: 16),
        AppButton.primary(label: _step == _Step.login ? l10n.next : l10n.signIn, block: true, size: AppButtonSize.lg, loading: _busy, onPressed: _submit),
        const SizedBox(height: 8),
        if (_step == _Step.verify && _method == 'telegram') AuthLink(label: l10n.resendCode, onTap: _resend),
        if (_step == _Step.password) AuthLink(label: l10n.forgotPassword, onTap: () => context.push(AppRoutes.forgot)),
        if (_step != _Step.login) AuthLink(label: l10n.useAnotherLogin, onTap: () => setState(_restart)),
        if (_step == _Step.login) AuthLink(label: '${l10n.noAccount} ${l10n.signUp}', onTap: () => context.push(AppRoutes.signup)),
      ],
    );
  }
}
