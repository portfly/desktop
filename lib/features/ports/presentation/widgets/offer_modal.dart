import 'package:flutter/material.dart';

import '../../../../core/format/dates.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/api_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_modal.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';
import 'port_layout.dart';

Future<void> showOfferModal(BuildContext context, {required PortsApi api, required int memberId, required bool closed}) => showAppModal<void>(
  context,
  builder: (_) => OfferModal(api: api, memberId: memberId, closed: closed),
);

class OfferModal extends StatefulWidget {
  const OfferModal({super.key, required this.api, required this.memberId, required this.closed});

  final PortsApi api;
  final int memberId;
  final bool closed;

  @override
  State<OfferModal> createState() => _OfferModalState();
}

class _OfferModalState extends State<OfferModal> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  HiringInfo? _info;
  List<PortOffer> _offers = const [];
  Object? _error;
  bool _busy = false;
  Map<String, String> _fields = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([widget.api.hiring(widget.memberId), widget.api.offers(widget.memberId)]);
      if (!mounted) return;
      setState(() {
        _info = results[0] as HiringInfo;
        _offers = results[1] as List<PortOffer>;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Future<void> _run(Future<void> Function() action, {String? success, bool closeAfter = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await runAction(context, action, success: success);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    if (closeAfter) {
      Navigator.pop(context);
    } else {
      await _load();
    }
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _fields = const {};
    });
    final amount = _amount.text.replaceAll(RegExp(r'\s'), '');
    final ok = await runAction(context, () async {
      try {
        await widget.api.sendOffer(widget.memberId, amount: amount, note: _note.text.trim());
      } on ApiException catch (e) {
        if (mounted) setState(() => _fields = e.fields);
        rethrow;
      }
    }, success: context.l10n.portOfferSent);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _amount.clear();
      _note.clear();
      await _load();
    }
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'accepted' => l10n.portOfferAccepted,
    'declined' => l10n.portOfferDeclined,
    'withdrawn' => l10n.portOfferWithdrawn,
    _ => l10n.portOfferPending,
  };

  BadgeTone _statusTone(String status) => switch (status) {
    'accepted' => BadgeTone.success,
    'declined' => BadgeTone.danger,
    'withdrawn' => BadgeTone.neutral,
    _ => BadgeTone.warning,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = _info;
    if (info == null) {
      return AppModal(
        title: l10n.portOffer,
        child: _error == null
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
              )
            : ErrorState(error: _error, onRetry: _load),
      );
    }
    final c = context.colors;
    final member = info.member;
    final owner = info.isOwnerSide;
    final other = owner ? member.user.name : (info.owner?.name ?? l10n.commonOwner);
    final canOffer = !widget.closed && owner && info.isOpen && info.budget != null;
    final pending = member.offer;
    final history = _offers.where((o) => o.status != 'pending').toList();
    return AppModal(
      title: owner ? l10n.portOfferTitleOwner(other) : l10n.portOfferTitleCandidate(info.portName),
      subtitle: owner ? l10n.portOfferForRole(member.title.isEmpty ? l10n.portApplicant : member.title, info.portName) : l10n.portOfferFrom(other),
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.close, onPressed: () => Navigator.pop(context)),
          if (canOffer && info.paymentVerified)
            AppButton.primary(
              label: pending == null ? l10n.portOfferSend : l10n.portOfferChange,
              icon: AppIcons.contract,
              loading: _busy,
              onPressed: _amount.text.trim().isEmpty ? null : _send,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FactRow(label: l10n.commonRole, value: member.title.isEmpty ? '—' : member.title),
          FactRow(label: l10n.portPrice, value: info.budget == null ? l10n.portNoFixedPrice : moneyText(info.budget, info.currency)),
          if (member.bid != null) FactRow(label: owner ? l10n.portOfferAsked : l10n.portOfferYourBid, value: moneyText(member.bid, info.currency)),
          if (member.days != null) FactRow(label: l10n.commonDeliveryTime, value: l10n.commonDaysCount(member.days!)),
          if (member.amount != null) FactRow(label: l10n.portOfferAgreed, value: moneyText(member.amount, info.currency)),
          if (pending != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.lg)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.portOfferPendingTitle,
                          style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textMuted),
                        ),
                      ),
                      StatusBadge(label: l10n.portOfferWaiting, tone: BadgeTone.warning),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(moneyText(pending.amount, info.currency), style: AppText.h2.copyWith(color: c.textStrong)),
                  if (pending.note.isNotEmpty) ...[const SizedBox(height: 6), Text(pending.note, style: AppText.body.copyWith(color: c.textBody))],
                  const SizedBox(height: 12),
                  if (!owner) ...[
                    Text(widget.closed ? l10n.portOfferClosedHint : l10n.portOfferAcceptHint(info.portName), style: AppText.small.copyWith(color: c.textDim)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (!widget.closed)
                          AppButton.primary(
                            label: l10n.portOfferAccept,
                            loading: _busy,
                            onPressed: () =>
                                _run(() => widget.api.answerOffer(widget.memberId, true), success: l10n.portOfferJoined(info.portName), closeAfter: true),
                          ),
                        AppButton(
                          label: l10n.commonDecline,
                          variant: AppButtonVariant.dangerSoft,
                          onPressed: _busy
                              ? null
                              : () => _run(() => widget.api.answerOffer(widget.memberId, false), success: l10n.portOfferDeclinedToast, closeAfter: true),
                        ),
                      ],
                    ),
                  ] else
                    Row(
                      children: [
                        Expanded(
                          child: Text(l10n.portOfferWaitingFor(other), style: AppText.small.copyWith(color: c.textDim)),
                        ),
                        if (!widget.closed)
                          AppButton(
                            label: l10n.portOfferWithdraw,
                            size: AppButtonSize.sm,
                            variant: AppButtonVariant.dangerSoft,
                            onPressed: _busy ? null : () => _run(() => widget.api.withdrawOffer(widget.memberId), success: l10n.portOfferWithdrawnToast),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ] else if (!owner && info.isOpen)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: PortNote(icon: AppIcons.infoCircle, text: l10n.portOfferNone),
            ),
          if (canOffer) ...[
            const SizedBox(height: 16),
            if (!info.paymentVerified)
              PortNote(icon: AppIcons.creditCard, text: l10n.portOfferPayFirst)
            else ...[
              AppFormField(
                label: l10n.portOfferAmount(info.currency),
                hint: l10n.portOfferAvailable(moneyText(info.available, info.currency)),
                error: _fields['amount'],
                child: AppTextField.number(controller: _amount, decimals: 0, invalid: _fields['amount'] != null, onChanged: (_) => setState(() {})),
              ),
              const SizedBox(height: 14),
              AppFormField(
                label: l10n.portOfferNote,
                hint: l10n.portOptional,
                error: _fields['note'],
                child: AppTextField(controller: _note, maxLines: 3, hint: l10n.portOfferNoteHint, invalid: _fields['note'] != null),
              ),
            ],
          ],
          if (history.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionLabel(l10n.portOfferHistory),
            const SizedBox(height: 6),
            Divided(
              children: [
                for (final o in history)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            moneyText(o.amount, info.currency),
                            style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(label: _statusLabel(l10n, o.status), tone: _statusTone(o.status)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        o.respondedAt == null
                            ? context.formatDateTime(o.createdAt)
                            : l10n.portOfferAnswered(context.formatDateTime(o.createdAt), context.formatDateTime(o.respondedAt)),
                        style: AppText.small.copyWith(color: c.textDim),
                      ),
                      if (o.note.isNotEmpty) Text(o.note, style: AppText.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
