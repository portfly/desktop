import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/app_services.dart';
import '../../../../core/format/dates.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/api_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/board.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/selection.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';
import '../widgets/offer_modal.dart';
import '../widgets/port_layout.dart';

const _stages = ['request', 'candidate', 'accepted', 'rejected'];

class HiringTab extends StatefulWidget {
  const HiringTab({super.key, required this.port, required this.api, required this.onChanged});

  final Port port;
  final PortsApi api;
  final Future<void> Function() onChanged;

  @override
  State<HiringTab> createState() => _HiringTabState();
}

class _HiringTabState extends State<HiringTab> {
  List<PortMember> _applicants = const [];
  Object? _error;
  bool _loading = true;
  String _stage = 'request';
  StreamSubscription<int?>? _portChanges;

  Port get _port => widget.port;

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
      final all = await widget.api.members(_port.id);
      if (!mounted) return;
      setState(() {
        _applicants = all.where((m) => m.status != 'invited').toList();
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

  int _count(String stage) => _applicants.where((m) => m.status == stage).length;

  String _stageLabel(AppLocalizations l10n, String stage) => switch (stage) {
    'request' => l10n.portStageRequested,
    'candidate' => l10n.portStageCandidates,
    'accepted' => l10n.portStageAccepted,
    _ => l10n.portStageRejected,
  };

  String _stageEmpty(AppLocalizations l10n, String stage) => switch (stage) {
    'request' => l10n.portStageRequestedEmpty,
    'candidate' => l10n.portStageCandidatesEmpty,
    'accepted' => l10n.portStageAcceptedEmpty,
    _ => l10n.portStageRejectedEmpty,
  };

  Future<void> _setHiring(bool open) async {
    final l10n = context.l10n;
    if (!open) {
      final ok = await showConfirm(
        context,
        title: l10n.portPauseTitle,
        message: l10n.portPauseMessage,
        confirmText: l10n.portPauseConfirm,
        cancelText: l10n.cancel,
      );
      if (!ok || !mounted) return;
    }
    final done = await runAction(
      context,
      () => widget.api.update(_port.uid, {'is_hiring': open}),
      success: open ? l10n.portHiringStartedToast : l10n.portHiringPausedToast,
    );
    if (done && mounted) await widget.onChanged();
  }

  Future<void> _move(
    PortMember member,
    String status, {
    required String title,
    required String message,
    required String confirm,
    required String success,
  }) async {
    final l10n = context.l10n;
    final ok = await showConfirm(context, title: title, message: message, confirmText: confirm, cancelText: l10n.cancel, danger: status == 'rejected');
    if (!ok || !mounted) return;
    final done = await runAction(context, () => widget.api.setStatus(member.id, status), success: success);
    if (!done || !mounted) return;
    await _load();
    if (status == 'accepted' || member.status == 'accepted') await widget.onChanged();
  }

  Future<void> _reject(PortMember m) {
    final l10n = context.l10n;
    return _move(
      m,
      'rejected',
      title: l10n.portRejectTitle(m.user.name),
      message: l10n.portRejectMessage,
      confirm: l10n.portReject,
      success: l10n.portRejected(m.user.name),
    );
  }

  Future<void> _reconsider(PortMember m) {
    final l10n = context.l10n;
    return _move(
      m,
      'request',
      title: l10n.portReconsiderTitle(m.user.name),
      message: l10n.portReconsiderMessage,
      confirm: l10n.portReconsiderConfirm,
      success: l10n.portMovedToRequested(m.user.name),
    );
  }

  Future<void> _toCandidate(PortMember m) {
    final l10n = context.l10n;
    final role = m.title.isEmpty ? l10n.commonMember : m.title;
    return _move(
      m,
      'candidate',
      title: l10n.portCandidateTitle(m.user.name),
      message: _port.isPaid ? l10n.portCandidateMessageOffer(role) : l10n.portCandidateMessage(role),
      confirm: l10n.commonAddToCandidates,
      success: l10n.portAddedCandidate(m.user.name),
    );
  }

  Future<void> _accept(PortMember m) {
    final l10n = context.l10n;
    final role = m.title.isEmpty ? l10n.commonMember : m.title;
    return _move(
      m,
      'accepted',
      title: l10n.portAcceptTitle(m.user.name),
      message: l10n.portAcceptMessage(m.user.name, _port.name, role),
      confirm: l10n.commonAccept,
      success: l10n.portJoinedPort(m.user.name, _port.name),
    );
  }

  Future<void> _offer(PortMember m) async {
    await showOfferModal(context, api: widget.api, memberId: m.id, closed: _port.isClosed);
    if (!mounted) return;
    await _load();
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    if (_loading) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent));
    if (_error != null && _applicants.isEmpty) {
      return Center(
        child: ErrorState(error: _error, onRetry: _load),
      );
    }
    final wide = context.boardWide;
    final shown = _applicants.where((m) => m.status == _stage).toList();
    final open = _port.isHiring && !_port.isClosed;
    return PortScroll(
      onRefresh: _load,
      children: [
        if (!wide)
          ChipGroup<String>(
            scrollable: true,
            options: [for (final s in _stages) ChoiceOption(value: s, label: _stageLabel(l10n, s), count: _count(s))],
            value: _stage,
            onChanged: (s) => setState(() => _stage = s),
          ),
        PortCard(
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: open ? c.success : c.textFaint, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _port.isClosed ? l10n.portHiringStateClosed : (open ? l10n.portHiringStateOpen : l10n.portHiringStatePaused),
                  style: AppText.caption.copyWith(color: c.textSecondary),
                ),
              ),
              if (!_port.isClosed) ...[
                const SizedBox(width: 8),
                if (open)
                  AppButton(label: l10n.portPause, icon: AppIcons.pause, size: AppButtonSize.sm, onPressed: () => _setHiring(false))
                else
                  AppButton.primary(label: l10n.commonStart, icon: AppIcons.play, size: AppButtonSize.sm, onPressed: () => _setHiring(true)),
              ],
            ],
          ),
        ),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, stage) in _stages.indexed) ...[if (i > 0) const SizedBox(width: 12), Expanded(child: _stageColumn(context, stage))],
            ],
          )
        else if (shown.isEmpty)
          EmptyState(icon: AppIcons.briefcasePlus, title: _stageEmpty(l10n, _stage))
        else
          PortCard(child: Divided(children: [for (final m in shown) _applicant(context, m)])),
      ],
    );
  }

  Widget _stageColumn(BuildContext context, String stage) {
    final c = context.colors;
    final l10n = context.l10n;
    final people = _applicants.where((m) => m.status == stage).toList();
    return Container(
      constraints: const BoxConstraints(minHeight: 200),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.xl)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _stageLabel(l10n, stage),
                    style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: c.textStrong),
                  ),
                ),
                CountBadge('${people.length}'),
              ],
            ),
          ),
          if (people.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
              child: Text(
                _stageEmpty(l10n, stage),
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: c.textDim),
              ),
            ),
          for (final m in people)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: AppRadius.all(AppRadius.lg),
                border: Border.all(color: c.borderSoft),
              ),
              child: _applicant(context, m),
            ),
        ],
      ),
    );
  }

  Widget _applicant(BuildContext context, PortMember m) {
    final l10n = context.l10n;
    final c = context.colors;
    final closed = _port.isClosed;
    final offer = m.offer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PortPerson(name: m.user.name, photo: m.user.photo, verified: m.user.verified, subtitle: m.title.isEmpty ? l10n.commonMember : m.title),
        if (m.note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('“${m.note}”', style: AppText.caption.copyWith(color: c.textSecondary, height: 1.5)),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('@${m.user.username}', style: AppText.small.copyWith(color: c.textDim)),
              if (m.createdAt != null) Text(l10n.portRequestedOn(context.formatDate(m.createdAt)), style: AppText.small.copyWith(color: c.textDim)),
              if (m.bid != null) Text(l10n.portAsked(moneyText(m.bid, m.currency)), style: AppText.small.copyWith(color: c.textDim)),
              if (m.days != null) Text(l10n.commonDaysCount(m.days!), style: AppText.small.copyWith(color: c.textDim)),
              if (offer != null) StatusBadge(label: l10n.portOfferBadge(moneyText(offer.amount, m.currency)), tone: BadgeTone.warning),
            ],
          ),
        ),
        if (!closed) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: switch (m.status) {
              'request' => [
                AppButton.primary(label: l10n.commonAddToCandidates, size: AppButtonSize.sm, onPressed: () => _toCandidate(m)),
                AppButton(label: l10n.portReject, size: AppButtonSize.sm, variant: AppButtonVariant.dangerSoft, onPressed: () => _reject(m)),
              ],
              'candidate' => [
                if (_port.isPaid)
                  AppButton.primary(
                    label: offer == null ? l10n.portOfferMake : l10n.portOfferChange,
                    icon: AppIcons.contract,
                    size: AppButtonSize.sm,
                    onPressed: () => _offer(m),
                  )
                else
                  AppButton.primary(label: l10n.commonAccept, size: AppButtonSize.sm, onPressed: () => _accept(m)),
                AppButton(label: l10n.portReject, size: AppButtonSize.sm, variant: AppButtonVariant.dangerSoft, onPressed: () => _reject(m)),
              ],
              'accepted' => [StatusBadge(label: l10n.portJoinedBadge, tone: BadgeTone.success)],
              _ => [AppButton(label: l10n.portReconsiderConfirm, size: AppButtonSize.sm, onPressed: () => _reconsider(m))],
            },
          ),
        ],
      ],
    );
  }
}
