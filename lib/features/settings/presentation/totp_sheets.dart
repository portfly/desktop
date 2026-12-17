import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../data/settings_api.dart';
import '../data/settings_models.dart';
import 'sheet_form.dart';

Future<void> showTotpSetupSheet(BuildContext context, SettingsApi api) => showAppModal<void>(
  context,
  size: ModalSize.sm,
  builder: (_) => TotpSetupSheet(api: api),
);

Future<bool> showTotpDisableSheet(BuildContext context, SettingsApi api) async =>
    await showAppModal<bool>(
      context,
      size: ModalSize.sm,
      builder: (_) => _TotpDisableSheet(api: api),
    ) ??
    false;

final _digits = FilteringTextInputFormatter.digitsOnly;

class TotpSetupSheet extends StatefulWidget {
  const TotpSetupSheet({super.key, required this.api});

  final SettingsApi api;

  @override
  State<TotpSetupSheet> createState() => _TotpSetupSheetState();
}

class _TotpSetupSheetState extends State<TotpSetupSheet> with SheetForm {
  final _password = TextEditingController();
  final _code = TextEditingController();
  TotpSetup? _setup;
  List<String>? _recovery;

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (busy) return;
    TotpSetup? setup;
    final ok = await submit(() async => setup = await widget.api.startTotp(_password.text));
    if (ok && mounted) setState(() => _setup = setup);
  }

  Future<void> _enable() async {
    if (busy) return;
    List<String>? codes;
    final ok = await submit(() async => codes = await widget.api.enableTotp(_code.text.trim()));
    if (ok && mounted) setState(() => _recovery = codes);
  }

  Future<void> _openApp() async {
    final uri = Uri.tryParse(_setup!.uri);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showToast(context, message, tone: ToastTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final recovery = _recovery;
    final setup = _setup;
    if (recovery != null) {
      return AppModal(
        title: l10n.settingsRecoveryTitle,
        footer: ModalActions(
          children: [
            AppButton(label: l10n.commonCopy, icon: AppIcons.copy, onPressed: () => _copy(recovery.join('\n'), l10n.settingsCodesCopied)),
            AppButton.primary(label: l10n.settingsSavedThem, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetNote(l10n.settingsRecoveryHint),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in recovery)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.sm)),
                    child: Text(
                      code,
                      textDirection: TextDirection.ltr,
                      style: AppText.body.copyWith(fontFamily: 'monospace', fontWeight: FontWeight.w600, color: c.textStrong),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    final svg = setup?.svg;
    return AppModal(
      title: l10n.settingsTotpSetupTitle,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.of(context).pop()),
          AppButton.primary(label: setup == null ? l10n.next : l10n.settingsTurnOn, loading: busy, onPressed: setup == null ? _start : _enable),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (setup == null)
            AppFormField(
              label: l10n.settingsConfirmPassword,
              error: fieldError('password'),
              child: AppTextField(
                controller: _password,
                obscureText: true,
                autocorrect: false,
                autofocus: true,
                invalid: fieldError('password') != null,
                onSubmitted: (_) => _start(),
              ),
            )
          else ...[
            SheetNote(l10n.settingsTotpScan),
            const SizedBox(height: 14),
            if (svg != null)
              Center(
                child: Container(
                  width: 200,
                  height: 200,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.all(AppRadius.md),
                    border: Border.all(color: c.border),
                  ),
                  child: SvgPicture.string(svg),
                ),
              ),
            const SizedBox(height: 12),
            Center(
              child: AppButton(label: l10n.settingsOpenAuthenticator, icon: AppIcons.externalLink, onPressed: _openApp),
            ),
            const SizedBox(height: 14),
            AppFormField(
              label: l10n.settingsManualKey,
              child: Container(
                padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
                constraints: const BoxConstraints(minHeight: 44),
                decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.lg)),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        setup.secret,
                        textDirection: TextDirection.ltr,
                        style: AppText.body.copyWith(fontFamily: 'monospace', fontWeight: FontWeight.w600, color: c.textStrong),
                      ),
                    ),
                    AppButton.ghost(label: l10n.commonCopy, size: AppButtonSize.sm, onPressed: () => _copy(setup.secret, l10n.settingsKeyCopied)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            AppFormField(
              label: l10n.settingsAppCode,
              error: fieldError('code'),
              child: AppTextField(
                controller: _code,
                keyboardType: TextInputType.number,
                inputFormatters: [_digits, LengthLimitingTextInputFormatter(6)],
                invalid: fieldError('code') != null,
                onSubmitted: (_) => _enable(),
              ),
            ),
          ],
          SheetError(generalError({'password', 'code'})),
        ],
      ),
    );
  }
}

class _TotpDisableSheet extends StatefulWidget {
  const _TotpDisableSheet({required this.api});

  final SettingsApi api;

  @override
  State<_TotpDisableSheet> createState() => _TotpDisableSheetState();
}

class _TotpDisableSheetState extends State<_TotpDisableSheet> with SheetForm {
  final _password = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (busy) return;
    final ok = await submit(() => widget.api.disableTotp(password: _password.text, code: _code.text.trim()));
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppModal(
      title: l10n.settingsTotpDisableTitle,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.of(context).pop(false)),
          AppButton(label: l10n.settingsDisable, variant: AppButtonVariant.danger, loading: busy, onPressed: _submit),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFormField(
            label: l10n.password,
            error: fieldError('password'),
            child: AppTextField(controller: _password, obscureText: true, autocorrect: false, invalid: fieldError('password') != null),
          ),
          const SizedBox(height: 14),
          AppFormField(
            label: l10n.authenticatorCode,
            error: fieldError('code'),
            child: AppTextField(controller: _code, autocorrect: false, invalid: fieldError('code') != null, onSubmitted: (_) => _submit()),
          ),
          SheetError(generalError({'password', 'code'})),
        ],
      ),
    );
  }
}
