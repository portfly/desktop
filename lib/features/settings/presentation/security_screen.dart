import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/json.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../data/settings_api.dart';
import '../data/settings_models.dart';
import 'password_sheet.dart';
import 'phone_sheets.dart';
import 'totp_sheets.dart';
import '../../../core/layout/page_width.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key, this.openPhone = false});

  final bool openPhone;

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  late final _services = AppServicesScope.of(context);
  late final SettingsApi _api = SettingsApi(_services.api);
  SecurityData? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load().then((_) {
      if (widget.openPhone && mounted && !(_services.auth.account?.phoneVerified ?? false)) _linkPhone();
    });
  }

  Future<void> _load() async {
    try {
      final (_, data) = await (_services.auth.reload(), _api.security()).wait;
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _done(String message) {
    showToast(context, message, tone: ToastTone.success);
    _load();
  }

  Future<void> _changePassword() async {
    if (await showPasswordSheet(context, _api) && mounted) _done(context.l10n.settingsPasswordChanged);
  }

  Future<void> _setupTotp() async {
    await showTotpSetupSheet(context, _api);
    if (mounted) _load();
  }

  Future<void> _disableTotp() async {
    if (await showTotpDisableSheet(context, _api) && mounted) _done(context.l10n.settingsTotpOff);
  }

  Future<void> _linkPhone() async {
    if (await showPhoneLinkSheet(context, _api) && mounted) _done(context.l10n.settingsPhoneLinked);
  }

  Future<void> _unlinkPhone() async {
    final linked = _services.auth.account?.hasTelegram ?? false;
    if (await showPhoneUnlinkSheet(context, _api, telegramLinked: linked) && mounted) _done(context.l10n.settingsPhoneUnlinked);
  }

  Future<void> _revoke(DeviceSession session) async {
    final l10n = context.l10n;
    final sure = await showConfirm(
      context,
      title: l10n.settingsSignOutDeviceTitle(session.platform.isEmpty ? l10n.settingsThisDeviceName : session.platform),
      message: l10n.settingsSignOutDeviceMessage,
      confirmText: l10n.settingsSignOut,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!sure || !mounted) return;
    final ok = await runAction(context, () => _api.revokeSession(session.id), success: l10n.settingsDeviceSignedOut);
    if (ok && mounted) _load();
  }

  Future<void> _revokeOthers() async {
    final l10n = context.l10n;
    final count = (_data?.sessions.length ?? 1) - 1;
    final sure = await showConfirm(
      context,
      title: l10n.settingsSignOutOthersTitle,
      message: l10n.settingsSignOutOthersMessage(count),
      confirmText: l10n.settingsSignOutOthers,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!sure || !mounted) return;
    final ok = await runAction(context, _api.revokeOthers, success: l10n.settingsOthersSignedOut);
    if (ok && mounted) _load();
  }

  Future<void> _logoutEverywhere() async {
    final l10n = context.l10n;
    final sure = await showConfirm(
      context,
      title: l10n.settingsSignOutEverywhereTitle,
      message: l10n.settingsSignOutEverywhereMessage,
      confirmText: l10n.settingsSignOutEverywhere,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!sure || !mounted) return;
    final auth = _services.auth;
    final ok = await runAction(context, _api.logoutEverywhere);
    if (ok) await auth.onSessionExpired();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(title: l10n.settingsSecurity, body: _body(l10n));
  }

  Widget _body(AppLocalizations l10n) {
    final data = _data;
    if (data == null) {
      if (_loading) {
        return Center(
          child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4, color: context.colors.accent)),
        );
      }
      return Center(
        child: ErrorState(
          error: _error,
          onRetry: () {
            setState(() => _loading = true);
            _load();
          },
        ),
      );
    }
    return RefreshIndicator(
      color: context.colors.accent,
      onRefresh: _load,
      child: ListenableBuilder(
        listenable: _services.auth,
        builder: (context, _) => PageWidth(
          maxWidth: kNarrowPageMaxWidth,
          builder: (context, inset) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: inset + const EdgeInsets.all(16),
            children: [_signIn(l10n), const SizedBox(height: 16), _sessions(l10n, data), const SizedBox(height: 16), _activity(l10n, data)],
          ),
        ),
      ),
    );
  }

  Widget _signIn(AppLocalizations l10n) {
    final account = _services.auth.account;
    final json = account?.json ?? const <String, Object?>{};
    final totp = json.object('two_factor')?.flag('totp') ?? false;
    final phone = account?.phoneVerified ?? false;
    final masked = json.stringOrNull('phone_masked');
    final changed = json.date('password_changed_at');
    return _Card(
      title: l10n.commonSignIn,
      children: [
        _SettingRow(
          title: l10n.password,
          hint: changed == null ? l10n.settingsPasswordHintNever : l10n.settingsPasswordChangedAgo(context.timeAgo(changed)),
          actions: [AppButton(label: l10n.changePassword, size: AppButtonSize.sm, onPressed: _changePassword)],
        ),
        _SettingRow(
          title: l10n.methodTotp,
          hint: totp ? l10n.settingsTotpOnHint : l10n.settingsTotpOffHint,
          badge: totp ? l10n.settingsEnabled : null,
          actions: [
            if (totp)
              AppButton(label: l10n.settingsDisable, size: AppButtonSize.sm, onPressed: _disableTotp)
            else
              AppButton.primary(label: l10n.settingsSetUp, size: AppButtonSize.sm, onPressed: _setupTotp),
          ],
        ),
        _SettingRow(
          title: l10n.settingsPhoneTelegram,
          hint: phone && masked != null ? l10n.settingsPhoneOnHint(masked) : l10n.settingsPhoneOffHint,
          badge: phone ? l10n.settingsConnected : null,
          actions: [
            if (phone) ...[
              AppButton(label: l10n.settingsChange, size: AppButtonSize.sm, onPressed: _linkPhone),
              AppButton(label: l10n.settingsDisconnect, variant: AppButtonVariant.dangerSoft, size: AppButtonSize.sm, onPressed: _unlinkPhone),
            ] else
              AppButton.primary(label: l10n.settingsConnect, size: AppButtonSize.sm, onPressed: _linkPhone),
          ],
          last: true,
        ),
      ],
    );
  }

  Widget _sessions(AppLocalizations l10n, SecurityData data) {
    final c = context.colors;
    final trusted = data.trusted;
    return _Card(
      title: l10n.settingsSessions,
      subtitle: data.sessions.isEmpty ? null : l10n.settingsSessionsCount(data.sessions.length),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (data.sessions.length > 1) AppButton(label: l10n.settingsSignOutOthers, size: AppButtonSize.sm, onPressed: trusted ? _revokeOthers : null),
              AppButton(
                label: l10n.settingsSignOutEverywhere,
                variant: AppButtonVariant.dangerSoft,
                size: AppButtonSize.sm,
                onPressed: trusted ? _logoutEverywhere : null,
              ),
            ],
          ),
        ),
        if (!trusted)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.md)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon(AppIcons.shield, size: 16, color: c.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.settingsSessionTooNew(context.formatDateTime(data.trustedAt)),
                    style: AppText.caption.copyWith(color: c.textSecondary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        for (final s in data.sessions)
          _Line(
            icon: s.isMobile ? AppIcons.smartphone : AppIcons.monitor,
            title: s.platform.isEmpty ? l10n.settingsUnknownDevice : s.platform,
            badge: s.current ? StatusBadge(label: l10n.settingsThisDevice, tone: BadgeTone.info) : null,
            meta: '${s.place.isEmpty ? l10n.settingsUnknownLocation : s.place} · ${s.current ? l10n.settingsActiveNow : context.timeAgo(s.lastActive)}',
            trailing: s.current ? null : AppButton(label: l10n.settingsSignOut, size: AppButtonSize.sm, onPressed: trusted ? () => _revoke(s) : null),
          ),
      ],
    );
  }

  Widget _activity(AppLocalizations l10n, SecurityData data) => _Card(
    title: l10n.settingsActivity,
    children: [
      if (data.activity.isEmpty) EmptyState(icon: AppIcons.clock, title: l10n.settingsNoActivity),
      for (final e in data.activity)
        _Line(
          icon: e.reset ? AppIcons.lock : AppIcons.logout,
          title: e.reset ? l10n.settingsEventReset : l10n.commonSignIn,
          badge: StatusBadge(
            label: switch (e.result) {
              SignInResult.success => l10n.settingsResultSuccess,
              SignInResult.failed => l10n.settingsResultFailed,
              SignInResult.incomplete => l10n.settingsResultIncomplete,
            },
            tone: switch (e.result) {
              SignInResult.success => BadgeTone.success,
              SignInResult.failed => BadgeTone.danger,
              SignInResult.incomplete => BadgeTone.neutral,
            },
          ),
          meta: [
            e.platform.isEmpty ? l10n.settingsUnknownDevice : e.platform,
            e.place.isEmpty ? l10n.settingsUnknownLocation : e.place,
            context.formatDateTime(e.when),
          ].join(' · '),
        ),
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children, this.subtitle});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.xl),
        border: Border.all(color: c.borderSoft),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(color: c.textStrong)),
                if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: AppText.caption.copyWith(color: c.textMuted))],
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.title, required this.hint, required this.actions, this.badge, this.last = false});

  final String title;
  final String hint;
  final String? badge;
  final List<Widget> actions;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: last ? null : Border(top: BorderSide(color: c.borderSoft)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
              ),
              if (badge != null) StatusBadge(label: badge!, tone: BadgeTone.success),
            ],
          ),
          const SizedBox(height: 3),
          Text(hint, style: AppText.caption.copyWith(color: c.textMuted, height: 1.5)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.title, required this.meta, this.badge, this.trailing});

  final AppIcons icon;
  final String title;
  final String meta;
  final Widget? badge;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.borderSoft)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.surface3, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: AppIcon(icon, size: 16, color: c.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                    ),
                    ?badge,
                  ],
                ),
                const SizedBox(height: 2),
                Text(meta, style: AppText.small.copyWith(color: c.textDim, height: 1.45)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}
