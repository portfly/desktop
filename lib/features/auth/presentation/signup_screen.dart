import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/app_settings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/l10n.dart';
import 'auth_frame.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();

  bool _busy = false;
  String? _error;
  Map<String, String> _fields = const {};

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _username.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (_password.text != _repeat.text) {
      setState(() => _fields = {'password2': l10n.passwordsDiffer});
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _fields = const {};
    });
    try {
      await AppServicesScope.of(context).auth.signup(
        username: _username.text.trim(),
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        password: _password.text,
        language: AppSettingsScope.of(context).locale.languageCode,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _fields = e.fields;
        _error = e.fields.isEmpty ? errorText(l10n, e) : null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String name, String label, TextEditingController controller, {bool secret = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: AppFormField(
      label: label,
      error: _fields[name],
      child: AppTextField(
        controller: controller,
        obscureText: secret,
        autocorrect: false,
        invalid: _fields[name] != null,
        textInputAction: TextInputAction.next,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthFrame(
      title: l10n.signupTitle,
      hint: l10n.signupHint,
      children: [
        AuthError(_error),
        _field('first_name', l10n.firstName, _first),
        _field('last_name', l10n.lastName, _last),
        _field('username', l10n.commonUsername, _username),
        _field('password', l10n.password, _password, secret: true),
        _field('password2', l10n.passwordRepeat, _repeat, secret: true),
        const SizedBox(height: 4),
        AppButton.primary(label: l10n.signUp, block: true, size: AppButtonSize.lg, loading: _busy, onPressed: _submit),
        const SizedBox(height: 8),
        AuthLink(label: '${l10n.haveAccount} ${l10n.signIn}', onTap: () => context.pop()),
      ],
    );
  }
}
