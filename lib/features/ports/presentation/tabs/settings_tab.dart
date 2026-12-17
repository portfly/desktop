import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_services.dart';
import '../../../../app/router.dart';
import '../../../../core/format/dates.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/api_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_modal.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/date_picker.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/selection.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';
import '../widgets/port_labels.dart';
import '../widgets/port_layout.dart';
import '../widgets/port_tags.dart';
import '../widgets/visibility_picker.dart';

bool _sameTags(List<PortTag> a, List<PortTag> b) => setEquals({for (final tag in a) tag.id}, {for (final tag in b) tag.id});

String plainAmount(String? value) {
  if (value == null) return '';
  return RegExp(r'^\d+\.00$').hasMatch(value) ? value.substring(0, value.length - 3) : value;
}

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key, required this.port, required this.api, required this.onChanged});

  final Port port;
  final PortsApi api;
  final Future<void> Function() onChanged;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _budget = TextEditingController();
  final _roles = TextEditingController();
  List<PortTag> _professions = const [];
  List<PortTag> _skills = const [];
  String? _deadline;
  String _status = 'track';
  String _visibility = 'public';
  Map<String, String> _fields = const {};
  List<PortPayment> _payments = const [];
  List<PortTransfer> _transfers = const [];
  bool _busy = false;
  bool _paying = false;

  Port get _port => widget.port;

  @override
  void initState() {
    super.initState();
    _reset();
    _loadPayments();
    if (_port.isClosed) _loadTransfers();
  }

  @override
  void didUpdateWidget(SettingsTab old) {
    super.didUpdateWidget(old);
    if (old.port != widget.port && !_dirty) _reset();
    if (!old.port.isClosed && widget.port.isClosed) _loadTransfers();
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _budget.dispose();
    _roles.dispose();
    super.dispose();
  }

  void _reset() {
    _name.text = _port.name;
    _desc.text = _port.desc;
    _budget.text = plainAmount(_port.budget);
    _roles.text = _port.roles.join(', ');
    _professions = _port.professions;
    _skills = _port.skills;
    _deadline = _port.deadline;
    _status = _port.status;
    _visibility = _port.visibility;
    _fields = const {};
  }

  String get _budgetValue => _budget.text.replaceAll(RegExp(r'\s'), '');

  List<String> get _roleList => _roles.text.split(',').map((r) => r.trim()).where((r) => r.isNotEmpty).toList();

  bool get _dirty =>
      _name.text.trim() != _port.name ||
      _desc.text != _port.desc ||
      _budgetValue != plainAmount(_port.budget) ||
      _roleList.join('|') != _port.roles.join('|') ||
      !_sameTags(_professions, _port.professions) ||
      !_sameTags(_skills, _port.skills) ||
      _deadline != _port.deadline ||
      _status != _port.status ||
      _visibility != _port.visibility;

  Future<void> _loadPayments() async {
    try {
      final list = await widget.api.payments(_port.id);
      if (mounted) setState(() => _payments = list);
    } catch (_) {
      if (mounted) setState(() => _payments = const []);
    }
  }

  Future<void> _loadTransfers() async {
    try {
      final list = await widget.api.transfers(_port.id);
      if (mounted) setState(() => _transfers = list);
    } catch (_) {
      if (mounted) setState(() => _transfers = const []);
    }
  }

  Future<void> _save() async {
    if (_busy || _port.isClosed) return;
    setState(() {
      _busy = true;
      _fields = const {};
    });
    final ok = await runAction(context, () async {
      try {
        await widget.api.update(_port.uid, {
          'name': _name.text.trim(),
          'deadline': _deadline,
          'desc': _desc.text,
          'status': _status,
          'budget': _budgetValue.isEmpty ? null : _budgetValue,
          'roles': _roleList,
          'profession_ids': [for (final tag in _professions) tag.id],
          'skill_ids': [for (final tag in _skills) tag.id],
          'visibility': _visibility,
        });
      } on ApiException catch (e) {
        if (mounted) setState(() => _fields = e.fields);
        rethrow;
      }
    }, success: context.l10n.portSettingsSaved);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      await widget.onChanged();
      if (mounted) setState(() {});
    }
  }

  Future<void> _pay() async {
    setState(() => _paying = true);
    final ok = await runAction(context, () => widget.api.startPayment(_port.id));
    if (!mounted) return;
    setState(() => _paying = false);
    if (ok) await _loadPayments();
  }

  Future<void> _openClose() async {
    ClosePlan? plan;
    final ok = await runAction(context, () async => plan = await widget.api.closePlan(_port.uid));
    if (!ok || plan == null || !mounted) return;
    final closed = await showAppModal<bool>(
      context,
      builder: (_) => _ClosePlanModal(api: widget.api, port: _port, plan: plan!),
    );
    if (closed == true && mounted) {
      await widget.onChanged();
      await _loadTransfers();
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.commonDeleteName(_port.name),
      message: l10n.portDeleteMessage,
      confirmText: l10n.portDeleteConfirm,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await runAction(context, () => widget.api.delete(_port.uid));
    if (done && mounted) {
      AppServicesScope.of(context).portsChanged.value++;
      context.go(AppRoutes.ports);
    }
  }

  String _paymentStatus(AppLocalizations l10n, String status) => switch (status) {
    'paid' => l10n.portPaymentPaid,
    'cancelled' => l10n.portPaymentCancelled,
    'refunded' => l10n.portPaymentRefunded,
    _ => l10n.portPaymentPending,
  };

  BadgeTone _paymentTone(String status) => switch (status) {
    'paid' => BadgeTone.success,
    'refunded' => BadgeTone.info,
    'cancelled' => BadgeTone.neutral,
    _ => BadgeTone.warning,
  };

  String _paymentHint(AppLocalizations l10n) {
    if (_port.paymentVerified) return l10n.portPayHintVerified(moneyText(_port.paidAmount, _port.currency));
    if (_port.isClosed) {
      return hasAmount(_port.paidAmount)
          ? l10n.portPaidOf(moneyText(_port.paidAmount, _port.currency), moneyText(_port.budget, _port.currency))
          : l10n.portPayHintNothing;
    }
    if (!_port.isPaid) return l10n.portPayHintNoPrice;
    if (_budgetValue != plainAmount(_port.budget)) return l10n.portPayHintSave;
    if (hasAmount(_port.paidAmount)) return l10n.portPaidOf(moneyText(_port.paidAmount, _port.currency), moneyText(_port.budget, _port.currency));
    return l10n.portPayHintPay(moneyText(_port.budget, _port.currency));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final closed = _port.isClosed;
    final dirty = _dirty;
    final due = unpaidCents(_port.budget, _port.paidAmount);
    final pending = _payments.where((p) => p.status == 'pending').firstOrNull;
    final statuses = portStatuses.where((s) => s != 'done' || closed).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: PortColumns(
            equal: true,
            main: [
              PortCard(
                title: l10n.portSettingsGeneral,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppFormField(
                      label: l10n.portName,
                      error: _fields['name'],
                      child: AppTextField(controller: _name, readOnly: closed, invalid: _fields['name'] != null, onChanged: (_) => setState(() {})),
                    ),
                    const SizedBox(height: 14),
                    AppFormField(
                      label: l10n.commonDueDate2,
                      error: _fields['deadline'],
                      child: DateField(
                        title: l10n.commonDueDate2,
                        value: _deadline == null ? null : DateTime.tryParse(_deadline!),
                        placeholder: l10n.commonNoDueDate,
                        clearLabel: l10n.dateClear,
                        enabled: !closed,
                        onChanged: (v) => setState(() => _deadline = v == null ? null : dateText(v)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppFormField(
                      label: l10n.commonDescription,
                      error: _fields['desc'],
                      child: AppTextField(
                        controller: _desc,
                        maxLines: 4,
                        readOnly: closed,
                        hint: l10n.portDescriptionHint,
                        invalid: _fields['desc'] != null,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ),
              PortCard(
                title: l10n.portSettingsJobPost,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppFormField(
                      label: l10n.commonStatus,
                      child: IgnorePointer(
                        ignoring: closed,
                        child: Opacity(
                          opacity: closed ? 0.55 : 1,
                          child: ChipGroup<String>(
                            options: [for (final s in statuses) ChoiceOption(value: s, label: portStatusLabel(l10n, s))],
                            value: _status,
                            onChanged: (v) => setState(() => _status = v),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppFormField(
                      label: l10n.portPriceLabel(portCurrency),
                      hint: _fields['budget'] == null ? (_port.paymentVerified ? l10n.commonPaymentVerified : l10n.portPriceVerifiedHint) : null,
                      error: _fields['budget'],
                      child: AppTextField.number(
                        controller: _budget,
                        decimals: 0,
                        readOnly: closed,
                        hint: l10n.portPriceHint,
                        invalid: _fields['budget'] != null,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppFormField(
                      label: l10n.portOpenRoles,
                      hint: l10n.portRolesHint,
                      error: _fields['roles'],
                      child: AppTextField(
                        controller: _roles,
                        readOnly: closed,
                        hint: l10n.portRolesPlaceholder,
                        invalid: _fields['roles'] != null,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(height: 14),
                    PortTagField(
                      kind: PortTagKind.professions,
                      api: widget.api,
                      value: _professions,
                      enabled: !closed,
                      error: _fields['profession_ids'],
                      onChanged: (v) => setState(() => _professions = v),
                    ),
                    const SizedBox(height: 14),
                    PortTagField(
                      kind: PortTagKind.skills,
                      api: widget.api,
                      value: _skills,
                      enabled: !closed,
                      error: _fields['skill_ids'],
                      onChanged: (v) => setState(() => _skills = v),
                    ),
                    const SizedBox(height: 14),
                    AppFormField(
                      label: l10n.portVisibility,
                      child: VisibilityPicker(value: _visibility, enabled: !closed, onChanged: (v) => setState(() => _visibility = v)),
                    ),
                  ],
                ),
              ),
            ],
            side: [
              PortCard(
                title: l10n.portPayment,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(_paymentHint(l10n), style: AppText.caption.copyWith(color: c.textSecondary, height: 1.45)),
                        ),
                        if (_port.paymentVerified)
                          StatusBadge(label: l10n.commonPaymentVerified, tone: BadgeTone.success)
                        else if (due > 0 && !closed) ...[
                          const SizedBox(width: 10),
                          AppButton.primary(
                            label: _paying ? l10n.portPayStarting : l10n.portPay('${formatCents(due)} ${_port.currency}'),
                            icon: AppIcons.creditCard,
                            loading: _paying,
                            onPressed: _budgetValue != plainAmount(_port.budget) ? null : _pay,
                          ),
                        ],
                      ],
                    ),
                    if (pending != null) ...[
                      const SizedBox(height: 10),
                      PortNote(
                        icon: AppIcons.clock,
                        text: l10n.portPaymentWaiting(moneyText(pending.amount, pending.currency), context.timeAgo(pending.createdAt)),
                      ),
                    ],
                    if (_payments.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Divided(
                        children: [
                          for (final p in _payments)
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        moneyText(p.amount, p.currency),
                                        style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                                      ),
                                      Text(
                                        p.paidAt == null
                                            ? context.formatDateTime(p.createdAt)
                                            : l10n.portPaymentPaidOn(context.formatDateTime(p.createdAt), context.formatDateTime(p.paidAt)),
                                        style: AppText.small.copyWith(color: c.textDim),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(label: _paymentStatus(l10n, p.status), tone: _paymentTone(p.status)),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              PortCard(
                title: l10n.commonCloseAndPayOut,
                child: closed
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(l10n.portClosedPaid, style: AppText.caption.copyWith(color: c.textSecondary)),
                              ),
                              StatusBadge(label: l10n.commonCompleted, tone: BadgeTone.success),
                            ],
                          ),
                          if (_transfers.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Divided(
                              children: [
                                for (final t in _transfers)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t.recipient.name,
                                              style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                                            ),
                                            Text(
                                              '${t.kind == 'refund' ? l10n.portTransferRefund : l10n.commonAgreedAmount} · ${l10n.portFeeLine(moneyText(t.amount, t.currency), moneyText(t.fee, t.currency))}',
                                              style: AppText.small.copyWith(color: c.textDim),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        moneyText(t.net, t.currency),
                                        style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: c.textStrong),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.portCloseHint, style: AppText.caption.copyWith(color: c.textSecondary, height: 1.45)),
                          const SizedBox(height: 12),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: AppButton(label: l10n.portCloseReview, icon: AppIcons.contract, onPressed: _openClose),
                          ),
                        ],
                      ),
              ),
              PortCard(
                title: l10n.portDangerZone,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.portDeleteHint, style: AppText.caption.copyWith(color: c.textSecondary, height: 1.45)),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppButton(label: l10n.portDeleteConfirm, icon: AppIcons.trash, variant: AppButtonVariant.dangerSoft, onPressed: _delete),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!closed && dirty)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.borderSoft)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.portUnsaved, style: AppText.caption.copyWith(color: c.textMuted)),
                  ),
                  AppButton.ghost(label: l10n.portDiscard, onPressed: _busy ? null : () => setState(_reset)),
                  const SizedBox(width: 8),
                  AppButton.primary(label: l10n.save, loading: _busy, onPressed: _save),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ClosePlanModal extends StatefulWidget {
  const _ClosePlanModal({required this.api, required this.port, required this.plan});

  final PortsApi api;
  final Port port;
  final ClosePlan plan;

  @override
  State<_ClosePlanModal> createState() => _ClosePlanModalState();
}

class _ClosePlanModalState extends State<_ClosePlanModal> {
  bool _busy = false;

  Future<void> _close() async {
    setState(() => _busy = true);
    final ok = await runAction(context, () => widget.api.close(widget.port.uid), success: context.l10n.portClosedToast);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final plan = widget.plan;
    final empty = plan.payouts.isEmpty && !hasAmount(plan.refund);
    return AppModal(
      title: l10n.portCloseModalTitle(widget.port.name),
      subtitle: l10n.portCloseModalHint,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
          AppButton(label: l10n.commonCloseAndPayOut, variant: AppButtonVariant.danger, loading: _busy, onPressed: _close),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (empty)
            Text(l10n.portCloseNothing, style: AppText.body.copyWith(color: c.textMuted))
          else
            Divided(
              children: [
                for (final p in plan.payouts)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.user.name,
                              style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                            ),
                            Text(
                              '${p.title.isEmpty ? l10n.commonMember : p.title} · ${l10n.portAgreed(moneyText(p.amount, plan.currency))}, ${l10n.portFee(moneyText(p.fee, plan.currency))}',
                              style: AppText.small.copyWith(color: c.textDim),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        moneyText(p.net, plan.currency),
                        style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: c.textStrong),
                      ),
                    ],
                  ),
                if (hasAmount(plan.refund))
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.commonYou,
                              style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                            ),
                            Text(l10n.portCloseRefund, style: AppText.small.copyWith(color: c.textDim)),
                          ],
                        ),
                      ),
                      Text(
                        moneyText(plan.refund, plan.currency),
                        style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: c.textStrong),
                      ),
                    ],
                  ),
              ],
            ),
          const SizedBox(height: 12),
          Text(
            hasAmount(plan.feeTotal)
                ? l10n.portClosePaidFee(moneyText(plan.paid, plan.currency), '${plan.feePercent}', moneyText(plan.feeTotal, plan.currency))
                : l10n.portClosePaid(moneyText(plan.paid, plan.currency)),
            style: AppText.small.copyWith(color: c.textDim),
          ),
        ],
      ),
    );
  }
}
