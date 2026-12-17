import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/app_services.dart';
import '../../../../core/format/dates.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/api_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_modal.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/selection.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';
import '../widgets/port_labels.dart';
import '../widgets/port_layout.dart';

class MembersTab extends StatefulWidget {
  const MembersTab({super.key, required this.port, required this.api, required this.onChanged});

  final Port port;
  final PortsApi api;
  final Future<void> Function() onChanged;

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
  List<PortMember> _members = const [];
  List<PortMember> _invites = const [];
  Object? _error;
  bool _loading = true;
  bool _busy = false;
  StreamSubscription<int?>? _portChanges;

  Port get _port => widget.port;
  bool get _canEdit => _port.isOwner && !_port.isClosed;

  @override
  void initState() {
    super.initState();
    _portChanges = AppServicesScope.of(context).portChangesOf(() => _port.id).listen((_) => _load());
    _load();
  }

  @override
  void dispose() {
    _portChanges?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        widget.api.members(_port.id, status: 'accepted'),
        if (_port.isOwner) widget.api.members(_port.id, status: 'invited') else Future.value(const <PortMember>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _members = results[0];
        _invites = results[1];
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _refresh() async {
    await _load();
    await widget.onChanged();
  }

  PortMember? _memberOf(PortUser user) {
    for (final m in _members) {
      if (m.user.id == user.id) return m;
    }
    return null;
  }

  bool _locked(PortMember? member) => member?.amount != null && (hasAmount(_port.paidAmount) || _port.paymentVerified);

  Future<void> _setAdmin(PortMember member, bool admin) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final ok = await runAction(
      context,
      () => widget.api.setAdmin(member.id, admin),
      success: admin ? l10n.portAdminOn(member.user.name) : l10n.portAdminOff(member.user.name),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) await _refresh();
  }

  Future<void> _remove(PortMember member) async {
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.portRemoveTitle(member.user.name),
      message: l10n.portRemoveMessage,
      confirmText: l10n.portRemove,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await runAction(context, () => widget.api.removeMember(member.id), success: l10n.portRemoved(member.user.name));
    if (done && mounted) await _refresh();
  }

  Future<void> _cancelInvite(PortMember invite) async {
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.portInviteCancelTitle(invite.user.name),
      message: l10n.portInviteCancelMessage,
      confirmText: l10n.portInviteCancel,
      cancelText: l10n.portKeep,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await runAction(context, () => widget.api.removeMember(invite.id), success: l10n.portInviteCancelled);
    if (done && mounted) await _load();
  }

  Future<void> _invite() async {
    final sent = await showAppModal<String>(
      context,
      builder: (_) => _InviteModal(api: widget.api, portId: _port.id),
    );
    if (sent != null && mounted) {
      showToast(context, context.l10n.portInviteSent(sent), tone: ToastTone.success);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    if (_loading) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent));
    if (_error != null && _members.isEmpty && _port.team.isEmpty) {
      return Center(
        child: ErrorState(error: _error, onRetry: _load),
      );
    }
    final me = AppServicesScope.of(context).auth.account?.id;
    return PortColumns(
      onRefresh: _refresh,
      main: [
        Row(
          children: [
            Expanded(
              child: Text(
                _port.isOwner || _port.isClosed
                    ? l10n.commonPeopleCount(_port.team.length)
                    : '${l10n.commonPeopleCount(_port.team.length)} · ${l10n.portOnlyOwnerManages}',
                style: AppText.caption.copyWith(color: c.textMuted),
              ),
            ),
            if (_canEdit) AppButton.primary(label: l10n.commonInviteMember, icon: AppIcons.userPlus, onPressed: _invite),
          ],
        ),
        PortCard(child: Divided(children: [for (final entry in _port.team) _memberRow(context, entry, me)])),
      ],
      side: [
        if (_invites.isNotEmpty)
          PortCard(
            title: l10n.portPendingInvites,
            child: Divided(
              children: [
                for (final i in _invites)
                  PortPerson(
                    name: i.user.name,
                    photo: i.user.photo,
                    verified: i.user.verified,
                    subtitle: ['@${i.user.username}', if (i.title.isNotEmpty) i.title, l10n.portInvitedAgo(context.timeAgo(i.createdAt))].join(' · '),
                    trailing: _port.isClosed
                        ? StatusBadge(label: l10n.portWaiting, tone: BadgeTone.warning)
                        : AppButton(
                            label: l10n.portInviteCancel,
                            size: AppButtonSize.sm,
                            variant: AppButtonVariant.dangerSoft,
                            onPressed: () => _cancelInvite(i),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _memberRow(BuildContext context, PortTeamEntry entry, int? me) {
    final l10n = context.l10n;
    final c = context.colors;
    final user = entry.user;
    final member = _memberOf(user);
    final isOwnerEntry = entry.role == 'owner';
    final subtitleParts = [
      isOwnerEntry ? l10n.commonOwner : (entry.title.isEmpty ? l10n.commonMember : entry.title),
      if (member?.amount != null) l10n.portAgreed(moneyText(member!.amount, member.currency)),
      if (_locked(member)) l10n.portLockedUntilClose,
    ];
    final controls = _canEdit && !isOwnerEntry && member != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PortPerson(
          name: user.name,
          photo: user.photo,
          verified: user.verified,
          tag: user.id == me ? l10n.commonYou : null,
          subtitle: subtitleParts.join(' · '),
          trailing: controls ? null : StatusBadge(label: portRoleLabel(l10n, entry.role), tone: entry.role == 'member' ? BadgeTone.neutral : BadgeTone.info),
        ),
        if (controls)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 48, top: 4),
            child: Row(
              children: [
                AppSwitch(value: entry.role == 'admin', label: l10n.portRoleAdmin, onChanged: _busy ? null : (v) => _setAdmin(member, v)),
                const SizedBox(width: 8),
                Text(l10n.portRoleAdmin, style: AppText.caption.copyWith(color: c.textMuted)),
                const Spacer(),
                if (!_locked(member))
                  AppIconButton(
                    icon: AppIcons.trash,
                    label: l10n.portRemoveTitle(user.name),
                    variant: AppIconButtonVariant.danger,
                    onPressed: () => _remove(member),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _InviteModal extends StatefulWidget {
  const _InviteModal({required this.api, required this.portId});

  final PortsApi api;
  final int portId;

  @override
  State<_InviteModal> createState() => _InviteModalState();
}

class _InviteModalState extends State<_InviteModal> {
  final _username = TextEditingController();
  final _title = TextEditingController();
  bool _busy = false;
  Map<String, String> _fields = const {};

  @override
  void dispose() {
    _username.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _username.text.trim().replaceFirst(RegExp(r'^@'), '');
    if (username.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _fields = const {};
    });
    final ok = await runAction(context, () async {
      try {
        await widget.api.invite(portId: widget.portId, username: username, title: _title.text.trim());
      } on ApiException catch (e) {
        if (mounted) setState(() => _fields = e.fields);
        rethrow;
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, username);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppModal(
      title: l10n.commonInviteMember,
      subtitle: l10n.portInviteHint,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
          AppButton.primary(label: l10n.portInviteSend, loading: _busy, onPressed: _username.text.trim().isEmpty ? null : _submit),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFormField(
            label: l10n.commonUsername,
            error: _fields['username'],
            child: AppTextField(
              controller: _username,
              autofocus: true,
              autocorrect: false,
              hint: l10n.portUsernameHint,
              invalid: _fields['username'] != null,
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 16),
          AppFormField(
            label: l10n.portMemberTitle,
            error: _fields['title'],
            child: AppTextField(controller: _title, hint: l10n.commonEGFrontendEngineer, invalid: _fields['title'] != null),
          ),
        ],
      ),
    );
  }
}
