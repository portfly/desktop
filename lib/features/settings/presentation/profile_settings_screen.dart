import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../app/app_services.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/date_picker.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../data/settings_api.dart';
import 'timezone_sheet.dart';
import '../../../core/layout/page_width.dart';

const bioLimit = 600;

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key, this.pickPhoto});

  final Future<String?> Function()? pickPhoto;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final SettingsApi _api = SettingsApi(AppServicesScope.of(context).api);
  late final _auth = AppServicesScope.of(context).auth;
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _bio;
  DateTime? _birthday;
  String _timezone = '';
  bool _hiring = true;
  bool _busy = false;

  bool get _verified => _auth.account?.isVerified ?? false;

  @override
  void initState() {
    super.initState();
    final account = _auth.account;
    final json = account?.json ?? const <String, Object?>{};
    _first = TextEditingController(text: account?.firstName ?? '');
    _last = TextEditingController(text: account?.lastName ?? '');
    _bio = TextEditingController(text: json.string('bio'));
    _birthday = _parseDay(json.stringOrNull('birthday'));
    _timezone = json.string('timezone');
    _hiring = json['is_hiring'] as bool? ?? true;
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _bio.dispose();
    super.dispose();
  }

  static DateTime? _parseDay(String? iso) {
    if (iso == null || iso.length < 10) return null;
    final parsed = DateTime.tryParse(iso.substring(0, 10));
    return parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final body = <String, Object?>{
      if (!_verified) 'first_name': _first.text.trim(),
      if (!_verified) 'last_name': _last.text.trim(),
      'bio': _bio.text.trim(),
      'birthday': _birthday == null ? null : DateFormat('yyyy-MM-dd').format(_birthday!),
      if (_timezone.isNotEmpty) 'timezone': _timezone,
    };
    final ok = await runAction(context, () => _api.updateProfile(body), success: context.l10n.saved);
    if (ok) await _auth.reload();
    if (mounted) setState(() => _busy = false);
  }

  String _usernameHint(AppLocalizations l10n, DateTime? next) {
    if (_verified) return l10n.settingsUsernameVerified;
    if (next != null) return l10n.settingsUsernameNext(context.formatDate(next));
    return l10n.settingsUsernameRule;
  }

  Future<void> _changeUsername() async {
    final done = await showAppModal<bool>(context, builder: (_) => _UsernameModal(api: _api));
    if (done != true || !mounted) return;
    await _auth.reload();
    if (mounted) showToast(context, context.l10n.settingsUsernameChanged, tone: ToastTone.success);
  }

  Future<void> _saveHiring(bool value) async {
    setState(() => _hiring = value);
    final ok = await runAction(context, () => _api.updateProfile({'is_hiring': value}));
    if (!mounted) return;
    if (ok) {
      await _auth.reload();
    } else {
      setState(() => _hiring = !value);
    }
  }

  Future<String?> _pickFile() async {
    final custom = widget.pickPhoto;
    if (custom != null) return custom();
    const images = XTypeGroup(
      label: 'images',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
      mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
      uniformTypeIdentifiers: ['public.image'],
    );
    return (await openFile(acceptedTypeGroups: [images]))?.path;
  }

  Future<void> _uploadPhoto() async {
    final path = await _pickFile();
    if (path == null || !mounted) return;
    setState(() => _busy = true);
    final ok = await runAction(context, () => _api.uploadPhoto(path), success: context.l10n.settingsPhotoUpdated);
    if (ok) await _auth.reload();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _removePhoto() async {
    final l10n = context.l10n;
    final sure = await showConfirm(
      context,
      title: l10n.settingsRemovePhotoTitle,
      message: l10n.settingsRemovePhotoMessage,
      confirmText: l10n.delete,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    final ok = await runAction(context, _api.deletePhoto, success: l10n.settingsPhotoRemoved);
    if (ok) await _auth.reload();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final pick = await showDatePickerSheet(
      context,
      title: context.l10n.settingsBirthday,
      min: DateTime(1900),
      max: DateTime(now.year, now.month, now.day),
      initial: _birthday,
      opensAt: DateTime(now.year - 25),
      clearLabel: context.l10n.dateClear,
    );
    if (pick != null && mounted) setState(() => _birthday = pick.value);
  }

  Future<void> _pickTimezone() async {
    final zone = await showTimezoneSheet(context, current: _timezone);
    if (zone != null && mounted) setState(() => _timezone = zone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return AppScaffold(
      title: l10n.navProfile,
      body: ListenableBuilder(
        listenable: _auth,
        builder: (context, _) {
          final account = _auth.account;
          return PageWidth(
            maxWidth: kNarrowPageMaxWidth,
            builder: (context, inset) => ListView(
              padding: inset + const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    UserAvatar(name: account?.displayName ?? '', photo: account?.photo, size: 64),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AppButton(label: l10n.settingsUploadPhoto, icon: AppIcons.upload, size: AppButtonSize.sm, onPressed: _busy ? null : _uploadPhoto),
                          if (account?.photo != null)
                            AppButton(
                              label: l10n.settingsRemovePhoto,
                              variant: AppButtonVariant.dangerSoft,
                              size: AppButtonSize.sm,
                              onPressed: _busy ? null : _removePhoto,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(l10n.settingsPhotoHint, style: AppText.small.copyWith(color: c.textDim, height: 1.45)),
                const SizedBox(height: 20),
                AppFormField(
                  label: l10n.commonUsername,
                  hint: _usernameHint(l10n, account?.usernameChangeAt),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '@${account?.username ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyLg.copyWith(fontWeight: FontWeight.w600, color: c.text),
                        ),
                      ),
                      const SizedBox(width: 10),
                      AppButton(
                        label: l10n.settingsChange,
                        size: AppButtonSize.sm,
                        onPressed: _busy || _verified || account?.usernameChangeAt != null ? null : _changeUsername,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppFormField(
                  label: l10n.firstName,
                  child: AppTextField(
                    controller: _first,
                    readOnly: _verified,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(height: 14),
                AppFormField(
                  label: l10n.lastName,
                  hint: _verified ? l10n.settingsVerifiedName : null,
                  child: AppTextField(
                    controller: _last,
                    readOnly: _verified,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(height: 14),
                AppFormField(
                  label: l10n.settingsBio,
                  hint: l10n.settingsBioHint,
                  child: AppTextField(
                    controller: _bio,
                    maxLines: 4,
                    inputFormatters: [LengthLimitingTextInputFormatter(bioLimit)],
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${_bio.text.length}/$bioLimit', style: AppText.small.copyWith(color: c.textDim)),
                  ),
                ),
                const SizedBox(height: 10),
                AppFormField(
                  label: l10n.settingsBirthday,
                  child: PickerField(
                    value: _birthday == null ? null : context.formatDate(_birthday),
                    hint: l10n.commonNotSet,
                    icon: AppIcons.calendar,
                    onTap: _pickBirthday,
                  ),
                ),
                const SizedBox(height: 14),
                AppFormField(
                  label: l10n.settingsTimezone,
                  child: PickerField(
                    value: _timezone.isEmpty ? null : _timezone.replaceAll('_', ' '),
                    hint: l10n.commonNotSet,
                    icon: AppIcons.globe,
                    onTap: _pickTimezone,
                  ),
                ),
                const SizedBox(height: 18),
                SelectTile(
                  title: l10n.commonOpenToWork,
                  hint: l10n.settingsOpenToWorkHint,
                  icon: AppIcons.briefcase,
                  onTap: _busy ? null : () => _saveHiring(!_hiring),
                  trailing: AppSwitch(value: _hiring, label: l10n.commonOpenToWork, onChanged: _busy ? null : _saveHiring),
                ),
                const SizedBox(height: 24),
                AppButton.primary(label: l10n.save, block: true, size: AppButtonSize.lg, loading: _busy, onPressed: _save),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PickerField extends StatelessWidget {
  const PickerField({super.key, required this.value, required this.hint, required this.icon, required this.onTap});

  final String? value;
  final String hint;
  final AppIcons icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: value ?? hint,
      builder: (context, state) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: state.active ? c.surface3 : c.surface2,
          borderRadius: AppRadius.all(AppRadius.lg),
          border: Border.all(color: state.focused ? c.accent : c.border, width: 1.5),
        ),
        child: Row(
          children: [
            AppIcon(icon, size: 18, color: c.textFaint),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value ?? hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyLg.copyWith(color: value == null ? c.textFaint : c.text),
              ),
            ),
            AppIcon(AppIcons.chevronDown, size: 16, color: c.textFaint),
          ],
        ),
      ),
    );
  }
}

class _UsernameModal extends StatefulWidget {
  const _UsernameModal({required this.api});

  final SettingsApi api;

  @override
  State<_UsernameModal> createState() => _UsernameModalState();
}

class _UsernameModalState extends State<_UsernameModal> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  Map<String, String> _fields = const {};

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final username = _username.text.trim().replaceFirst('@', '').toLowerCase();
    if (_busy || username.isEmpty) return;
    final sure = await showConfirm(
      context,
      title: l10n.settingsUsernameConfirmTitle(username),
      message: l10n.settingsUsernameConfirmHint,
      confirmText: l10n.settingsUsernameChange,
      cancelText: l10n.cancel,
    );
    if (!sure || !mounted) return;
    setState(() {
      _busy = true;
      _fields = const {};
    });
    final ok = await runAction(context, () async {
      try {
        await widget.api.changeUsername(username: _username.text.trim(), password: _password.text);
      } on ApiException catch (e) {
        if (mounted) setState(() => _fields = e.fields);
        rethrow;
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppModal(
      title: l10n.settingsUsernameChange,
      subtitle: l10n.settingsUsernameWarning,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
          AppButton.primary(label: l10n.settingsUsernameChange, loading: _busy, onPressed: _submit),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFormField(
            label: l10n.settingsUsernameNew,
            error: _fields['username'],
            child: AppTextField(controller: _username, autofocus: true, autocorrect: false, invalid: _fields['username'] != null),
          ),
          const SizedBox(height: 14),
          AppFormField(
            label: l10n.settingsCurrentPassword,
            error: _fields['password'],
            child: AppTextField(controller: _password, obscureText: true, autocorrect: false, invalid: _fields['password'] != null),
          ),
        ],
      ),
    );
  }
}
