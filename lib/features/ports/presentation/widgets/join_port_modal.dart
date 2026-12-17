import 'package:flutter/material.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/api_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_modal.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/selection.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';

Future<bool?> showJoinPortModal(BuildContext context, {required PortsApi api, required Port port}) => showAppModal<bool>(
  context,
  builder: (_) => _JoinPortModal(api: api, port: port),
);

class _JoinPortModal extends StatefulWidget {
  const _JoinPortModal({required this.api, required this.port});

  final PortsApi api;
  final Port port;

  @override
  State<_JoinPortModal> createState() => _JoinPortModalState();
}

class _JoinPortModalState extends State<_JoinPortModal> {
  final _role = TextEditingController();
  final _note = TextEditingController();
  final _bid = TextEditingController();
  final _days = TextEditingController();
  late String _picked = widget.port.roles.isEmpty ? '' : widget.port.roles.first;
  bool _busy = false;
  Map<String, String> _fields = const {};

  @override
  void dispose() {
    _role.dispose();
    _note.dispose();
    _bid.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _fields = const {};
    });
    final bid = _bid.text.replaceAll(RegExp(r'\s'), '');
    final days = int.tryParse(_days.text.replaceAll(RegExp(r'\s'), ''));
    final ok = await runAction(context, () async {
      try {
        await widget.api.join(
          widget.port.uid,
          role: widget.port.roles.isEmpty ? _role.text.trim() : _picked,
          note: _note.text.trim(),
          bid: bid.isEmpty ? null : bid,
          days: days,
        );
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
    final port = widget.port;
    return AppModal(
      title: l10n.portJoinTitle,
      subtitle: l10n.portJoinHint(port.name),
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
          AppButton.primary(label: l10n.commonSendRequest, loading: _busy, onPressed: _submit),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFormField(
            label: l10n.commonRole,
            error: _fields['role'],
            child: port.roles.isEmpty
                ? AppTextField(controller: _role, hint: l10n.commonEGFrontendEngineer, invalid: _fields['role'] != null)
                : ChipGroup<String>(
                    options: [for (final r in port.roles) ChoiceOption(value: r, label: r)],
                    value: _picked,
                    onChanged: (v) => setState(() => _picked = v),
                  ),
          ),
          const SizedBox(height: 16),
          AppFormField(
            label: l10n.commonMessage,
            hint: l10n.commonNoPhoneEMail,
            error: _fields['note'],
            child: AppTextField(controller: _note, maxLines: 4, hint: l10n.commonWhyYouAreA, invalid: _fields['note'] != null),
          ),
          if (port.isPaid) ...[
            const SizedBox(height: 16),
            AppFormField(
              label: l10n.portJoinPrice(port.currency),
              hint: l10n.portOptional,
              error: _fields['bid'],
              child: AppTextField.number(
                controller: _bid,
                hint: l10n.commonPortPricePrice(moneyText(port.budget, port.currency)),
                invalid: _fields['bid'] != null,
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppFormField(
            label: l10n.commonDeliveryTime,
            hint: l10n.portOptional,
            error: _fields['days'],
            child: AppTextField.number(controller: _days, decimals: 0, hint: l10n.commonDaysEG14, invalid: _fields['days'] != null),
          ),
          if (_fields['detail'] != null) ...[
            const SizedBox(height: 12),
            Text(_fields['detail']!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
