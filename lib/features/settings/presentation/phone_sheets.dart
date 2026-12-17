import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/format/phone.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/error_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/selection.dart';
import '../../../l10n/l10n.dart';
import '../data/settings_api.dart';
import '../data/settings_models.dart';
import 'sheet_form.dart';

Future<bool> showPhoneLinkSheet(BuildContext context, SettingsApi api) async =>
    await showAppModal<bool>(
      context,
      size: ModalSize.sm,
      builder: (_) => _PhoneLinkSheet(api: api),
    ) ??
    false;

Future<bool> showPhoneUnlinkSheet(BuildContext context, SettingsApi api, {required bool telegramLinked}) async =>
    await showAppModal<bool>(
      context,
      size: ModalSize.sm,
      builder: (_) => _PhoneUnlinkSheet(api: api, telegramLinked: telegramLinked),
    ) ??
    false;

mixin _Countdown<T extends StatefulWidget> on State<T> {
  Timer? _timer;
  int resendIn = 0;

  void startCountdown(int seconds) {
    _timer?.cancel();
    setState(() => resendIn = seconds);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => resendIn = resendIn - 1);
      if (resendIn <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class _Proof extends StatelessWidget {
  const _Proof({required this.methods, required this.method, required this.controller, required this.onMethod, this.error});

  final List<String> methods;
  final String method;
  final TextEditingController controller;
  final ValueChanged<String> onMethod;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    String option(String m) => switch (m) {
      'telegram' => l10n.settingsProofTelegramOption,
      'totp' => l10n.methodTotp,
      _ => l10n.settingsProofSessionOption,
    };
    final (String label, String hint) = switch (method) {
      'telegram' => (l10n.settingsProofTelegramLabel, l10n.settingsProofTelegramHint),
      'totp' => (l10n.authenticatorCode, l10n.settingsProofTotpHint),
      _ => ('', l10n.settingsProofSessionHint),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (methods.length > 1) ...[
          Text(
            l10n.settingsProofConfirmWith,
            style: AppText.caption.copyWith(fontWeight: FontWeight.w500, color: c.textMuted),
          ),
          const SizedBox(height: 7),
          ChipGroup<String>(
            options: [for (final m in methods) ChoiceOption(value: m, label: option(m))],
            value: method,
            onChanged: onMethod,
          ),
          const SizedBox(height: 12),
        ],
        if (method == 'session')
          SheetNote(hint)
        else
          AppFormField(
            label: label,
            hint: hint,
            error: error,
            child: AppTextField(controller: controller, autocorrect: false, invalid: error != null, keyboardType: TextInputType.number),
          ),
      ],
    );
  }
}

mixin _ProofState<T extends StatefulWidget> on State<T> {
  List<String> methods = const [];
  String method = '';

  void setMethods(List<String> next) {
    final kept = next.contains(method) ? method : '';
    setState(() {
      methods = next;
      method = kept.isNotEmpty ? kept : (next.contains('telegram') ? 'telegram' : (next.firstOrNull ?? ''));
    });
  }
}

class _PhoneLinkSheet extends StatefulWidget {
  const _PhoneLinkSheet({required this.api});

  final SettingsApi api;

  @override
  State<_PhoneLinkSheet> createState() => _PhoneLinkSheetState();
}

class _PhoneLinkSheetState extends State<_PhoneLinkSheet> with SheetForm, _Countdown, _ProofState {
  final _phone = TextEditingController(text: '+');
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _proof = TextEditingController();
  PhoneCodeSent? _sent;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _code.dispose();
    _proof.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (busy) return;
    PhoneCodeSent? sent;
    await submit(() async => sent = await widget.api.requestPhone(phone: PhoneNumber.normalize(_phone.text), password: _password.text));
    if (!mounted) return;
    final received = sent;
    if (received != null) {
      _code.clear();
      _proof.clear();
      setState(() => _sent = received);
      setMethods(received.currentMethods);
      startCountdown(received.resendIn);
    } else if (error?.code == 'too_soon') {
      startCountdown((error!.data['resend_in'] as num?)?.toInt() ?? 0);
    }
  }

  Future<void> _confirm() async {
    if (busy) return;
    final ok = await submit(() => widget.api.verifyPhone(code: _code.text.trim(), method: method.isEmpty ? null : method, methodCode: _proof.text.trim()));
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else if (error?.code == 'current_proof_required') {
      setMethods([for (final m in (error!.data['current_methods'] as List?) ?? const []) '$m']);
    }
  }

  Future<void> _openBot() async {
    final uri = Uri.tryParse(_sent?.botUrl ?? '');
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final sent = _sent;
    final proofError = error?.code == 'wrong_current_code' ? errorText(l10n, error) : null;
    return AppModal(
      title: l10n.settingsLinkPhoneTitle,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.of(context).pop(false)),
          AppButton.primary(
            label: sent == null ? l10n.sendCode : l10n.settingsConfirm,
            loading: busy,
            onPressed: sent == null ? (resendIn > 0 ? null : _send) : _confirm,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sent == null) ...[
            AppFormField(
              label: l10n.settingsPhoneNumber,
              error: fieldError('phone'),
              child: AppTextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [PhoneInputFormatter()],
                autocorrect: false,
                autofocus: true,
                invalid: fieldError('phone') != null,
                hint: '+998 90 123 45 67',
              ),
            ),
            const SizedBox(height: 14),
            AppFormField(
              label: l10n.password,
              error: fieldError('password'),
              child: AppTextField(
                controller: _password,
                obscureText: true,
                autocorrect: false,
                invalid: fieldError('password') != null,
                onSubmitted: (_) => _send(),
              ),
            ),
            if (resendIn > 0) ...[const SizedBox(height: 12), SheetNote(l10n.settingsResendIn(resendIn))],
          ] else ...[
            SheetNote(l10n.settingsPhoneCodeWaiting(sent.maskedPhone)),
            const SizedBox(height: 14),
            AppFormField(
              label: l10n.code,
              error: fieldError('code'),
              child: AppTextField(
                controller: _code,
                keyboardType: TextInputType.number,
                autocorrect: false,
                invalid: fieldError('code') != null,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.md)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SheetNote(l10n.settingsBotStep),
                  const SizedBox(height: 10),
                  AppButton(label: l10n.settingsOpenBot, icon: AppIcons.send, onPressed: _openBot),
                ],
              ),
            ),
            if (methods.isNotEmpty) ...[
              const SizedBox(height: 14),
              _Proof(methods: methods, method: method, controller: _proof, onMethod: (m) => setState(() => method = m), error: proofError),
            ],
            const SizedBox(height: 10),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                if (resendIn <= 0)
                  AppButton.ghost(label: l10n.resendCode, size: AppButtonSize.sm, onPressed: busy ? null : _send)
                else
                  Text(l10n.settingsResendIn(resendIn), style: AppText.caption.copyWith(color: c.textMuted)),
                AppButton.ghost(label: l10n.settingsChangeNumber, size: AppButtonSize.sm, onPressed: () => setState(() => _sent = null)),
              ],
            ),
          ],
          SheetError(error?.code == 'wrong_current_code' ? null : generalError({'phone', 'password', 'code'})),
        ],
      ),
    );
  }
}

class _PhoneUnlinkSheet extends StatefulWidget {
  const _PhoneUnlinkSheet({required this.api, required this.telegramLinked});

  final SettingsApi api;
  final bool telegramLinked;

  @override
  State<_PhoneUnlinkSheet> createState() => _PhoneUnlinkSheetState();
}

class _PhoneUnlinkSheetState extends State<_PhoneUnlinkSheet> with SheetForm, _Countdown, _ProofState {
  final _password = TextEditingController();
  final _proof = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _proof.dispose();
    super.dispose();
  }

  Future<void> _unlink({required bool withProof}) async {
    if (busy) return;
    PhoneUnlinkPending? pending;
    final ok = await submit(
      () async => pending = await widget.api.unlinkPhone(
        password: _password.text,
        method: withProof && method.isNotEmpty ? method : null,
        methodCode: _proof.text.trim(),
      ),
    );
    if (!mounted || !ok) return;
    final next = pending;
    if (next != null) {
      _proof.clear();
      setMethods(next.currentMethods);
      startCountdown(next.resendIn);
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final proofing = methods.isNotEmpty;
    final proofError = error?.code == 'wrong_current_code' ? errorText(l10n, error) : null;
    return AppModal(
      title: l10n.settingsUnlinkPhoneTitle,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.of(context).pop(false)),
          AppButton(
            label: widget.telegramLinked && !proofing ? l10n.next : l10n.settingsDisconnect,
            variant: AppButtonVariant.danger,
            loading: busy,
            onPressed: () => _unlink(withProof: proofing),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetNote(l10n.settingsUnlinkPhoneHint),
          const SizedBox(height: 14),
          if (!proofing)
            AppFormField(
              label: l10n.password,
              error: fieldError('password'),
              child: AppTextField(
                controller: _password,
                obscureText: true,
                autocorrect: false,
                invalid: fieldError('password') != null,
                onSubmitted: (_) => _unlink(withProof: false),
              ),
            )
          else ...[
            _Proof(methods: methods, method: method, controller: _proof, onMethod: (m) => setState(() => method = m), error: proofError),
            if (method == 'telegram') ...[
              const SizedBox(height: 10),
              if (resendIn <= 0)
                AppButton.ghost(label: l10n.resendCode, size: AppButtonSize.sm, onPressed: busy ? null : () => _unlink(withProof: false))
              else
                Text(l10n.settingsResendIn(resendIn), style: AppText.caption.copyWith(color: c.textMuted)),
            ],
          ],
          if (resendIn > 0 && !proofing) ...[const SizedBox(height: 12), SheetNote(l10n.settingsResendIn(resendIn))],
          SheetError(error?.code == 'wrong_current_code' ? null : generalError({'password'})),
        ],
      ),
    );
  }
}
