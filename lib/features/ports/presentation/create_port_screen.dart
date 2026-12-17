import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/date_picker.dart';
import '../../../core/widgets/selection.dart';
import '../../../l10n/l10n.dart';
import '../data/port_models.dart';
import '../data/ports_api.dart';
import 'widgets/port_labels.dart';
import 'widgets/port_layout.dart';
import 'widgets/port_tags.dart';
import 'widgets/visibility_picker.dart';

const _wideBreakpoint = 880.0;
const _stepCount = 3;
const _maxRoles = 10;
const _maxRoleLength = 50;
const _maxDays = 365;
const _pricePresets = [100, 500, 1000, 5000];
const _deadlinePresets = [7, 30, 90];
const _fieldSteps = {'name': 0, 'desc': 0, 'budget': 1, 'deadline': 1, 'visibility': 2, 'roles': 2, 'profession_ids': 2, 'skill_ids': 2};

/// Port yaratish — to'liq ekranli forma. Telefon faqat public port uchun kerak: buni server aytadi (phone_required).
Future<void> openCreatePort(BuildContext context) async {
  await context.push(AppRoutes.newPort);
}

/// Telefonda 3 bosqich, keng ekranda bitta forma va yonida jonli ko'rinish.
class CreatePortScreen extends StatefulWidget {
  const CreatePortScreen({super.key});

  @override
  State<CreatePortScreen> createState() => _CreatePortScreenState();
}

class _CreatePortScreenState extends State<CreatePortScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _budget = TextEditingController();
  final _role = TextEditingController();
  late final PortsApi _api = PortsApi(AppServicesScope.of(context).api);
  String? _due;
  late final String _initialVisibility = (AppServicesScope.of(context).auth.account?.phoneVerified ?? true) ? 'public' : 'private';
  late String _visibility = _initialVisibility;
  List<String> _roles = const [];
  List<PortTag> _professions = const [];
  List<PortTag> _skills = const [];
  int _step = 0;
  bool _busy = false;
  Map<String, String> _fields = const {};

  bool get _valid => _name.text.trim().isNotEmpty;

  bool get _dirty =>
      _valid ||
      _desc.text.trim().isNotEmpty ||
      _budget.text.isNotEmpty ||
      _due != null ||
      _roles.isNotEmpty ||
      _professions.isNotEmpty ||
      _skills.isNotEmpty ||
      _visibility != _initialVisibility;

  bool get _wide => MediaQuery.sizeOf(context).width >= _wideBreakpoint;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _budget.dispose();
    _role.dispose();
    super.dispose();
  }

  List<String> get _allRoles {
    final pending = _role.text.trim();
    return pending.isEmpty || _roles.contains(pending) || _roles.length >= _maxRoles ? _roles : [..._roles, pending];
  }

  void _addRole() {
    final roles = _allRoles;
    setState(() {
      _roles = roles;
      _role.clear();
    });
  }

  void _setDays(int days) {
    final now = DateTime.now();
    setState(() => _due = dateText(DateTime(now.year, now.month, now.day + days)));
  }

  Future<void> _leave() async {
    if (_step > 0 && !_wide) {
      setState(() => _step--);
      return;
    }
    final l10n = context.l10n;
    if (_dirty) {
      final ok = await showConfirm(
        context,
        title: l10n.portCreateDiscardTitle,
        message: l10n.portCreateDiscardHint,
        confirmText: l10n.portCreateDiscard,
        cancelText: l10n.cancel,
      );
      if (!ok) return;
    }
    if (mounted) context.pop();
  }

  Future<void> _submit() async {
    if (_busy || !_valid) return;
    final roles = _allRoles;
    setState(() {
      _busy = true;
      _fields = const {};
      _roles = roles;
      _role.clear();
    });
    final services = AppServicesScope.of(context);
    final budget = _budget.text.replaceAll(RegExp(r'\s'), '');
    Port? created;
    await runAction(context, () async {
      try {
        created = await _api.create(
          name: _name.text.trim(),
          desc: _desc.text.trim(),
          visibility: _visibility,
          budget: budget.isEmpty ? null : budget,
          deadline: _due,
          roles: roles,
          professions: _professions,
          skills: _skills,
        );
      } on ApiException catch (e) {
        if (mounted) _showFieldErrors(e.fields);
        rethrow;
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final port = created;
    if (port == null) return;
    services.portsChanged.value++;
    context.pushReplacement(AppRoutes.port(port.uid));
  }

  void _showFieldErrors(Map<String, String> fields) {
    final steps = [for (final key in fields.keys) ?_fieldSteps[key]];
    setState(() {
      _fields = fields;
      if (steps.isNotEmpty) _step = steps.reduce((a, b) => a < b ? a : b);
    });
  }

  void _next() {
    if (_step < _stepCount - 1) {
      FocusScope.of(context).unfocus();
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_dirty && (_wide || _step == 0),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AppScaffold(title: l10n.commonNewPort, showTools: false, onBack: _leave, body: _wide ? _wideBody(l10n) : _steppedBody(l10n)),
    );
  }

  List<(String, String)> _titles(AppLocalizations l10n) => [
    (l10n.portStepBasicsTitle, l10n.portStepBasicsHint),
    (l10n.portStepTermsTitle, l10n.portStepTermsHint),
    (l10n.portStepTeamTitle, l10n.portStepTeamHint),
  ];

  Widget _section(int step) => switch (step) {
    0 => _basics(),
    1 => _terms(),
    _ => _team(),
  };

  Widget _steppedBody(AppLocalizations l10n) {
    final c = context.colors;
    final (title, hint) = _titles(l10n)[_step];
    final last = _step == _stepCount - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: _StepBar(step: _step),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: AppDurations.medium,
            child: SingleChildScrollView(
              key: ValueKey(_step),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.portStepOf('${_step + 1}', '$_stepCount'),
                    style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.link),
                  ),
                  const SizedBox(height: 6),
                  Text(title, style: AppText.h1.copyWith(color: c.textStrong)),
                  const SizedBox(height: 4),
                  Text(hint, style: AppText.body.copyWith(color: c.textMuted)),
                  const SizedBox(height: 24),
                  _section(_step),
                  if (last) ...[const SizedBox(height: 24), _preview(l10n)],
                ],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.borderSoft)),
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                if (_step > 0) ...[AppButton.ghost(label: l10n.back, onPressed: _busy ? null : () => setState(() => _step--)), const SizedBox(width: 10)],
                Expanded(
                  child: AppButton.primary(
                    label: last ? l10n.portCreateAction : l10n.portNext,
                    iconRight: last ? null : AppIcons.chevronRight,
                    size: AppButtonSize.lg,
                    block: true,
                    loading: _busy,
                    onPressed: _valid ? _next : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _wideBody(AppLocalizations l10n) {
    final titles = _titles(l10n);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 12, 32),
                children: [
                  for (var i = 0; i < _stepCount; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    PortCard(title: titles[i].$1, subtitle: titles[i].$2, padding: const EdgeInsets.all(20), child: _section(i)),
                  ],
                ],
              ),
            ),
            SizedBox(
              width: 360,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 16, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _preview(l10n),
                    const SizedBox(height: 14),
                    AppButton.primary(label: l10n.portCreateAction, size: AppButtonSize.lg, block: true, loading: _busy, onPressed: _valid ? _submit : null),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(AppLocalizations l10n) {
    final budget = _budget.text.replaceAll(RegExp(r'\s'), '');
    return _PortPreview(
      name: _name.text.trim(),
      desc: _desc.text.trim(),
      price: budget.isEmpty ? null : '$portCurrency $budget',
      due: _due == null ? null : DateTime.tryParse(_due!),
      visibility: _visibility,
      roles: _allRoles,
    );
  }

  Widget _basics() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          label: l10n.portName,
          required: true,
          error: _fields['name'],
          child: AppTextField(
            controller: _name,
            autofocus: true,
            hint: l10n.portNameHint,
            invalid: _fields['name'] != null,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 18),
        AppFormField(
          label: l10n.commonDescription,
          hint: l10n.portOptional,
          error: _fields['desc'],
          child: AppTextField(
            controller: _desc,
            maxLines: 6,
            hint: l10n.portDescriptionHint,
            invalid: _fields['desc'] != null,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _terms() {
    final l10n = context.l10n;
    final now = DateTime.now();
    final budget = _budget.text.replaceAll(RegExp(r'\s'), '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          label: l10n.portPriceLabel(portCurrency),
          hint: l10n.portOptional,
          error: _fields['budget'],
          child: AppTextField.number(
            controller: _budget,
            decimals: 0,
            icon: AppIcons.dollar,
            invalid: _fields['budget'] != null,
            hint: l10n.portPriceHint,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final price in _pricePresets)
              PresetButton(label: '\$$price', active: budget == '$price', onTap: () => setState(() => _budget.text = '$price')),
          ],
        ),
        const SizedBox(height: 22),
        AppFormField(
          label: l10n.commonDueDate2,
          hint: l10n.portOptional,
          error: _fields['deadline'],
          child: DateField(
            title: l10n.commonDueDate2,
            value: _due == null ? null : DateTime.tryParse(_due!),
            placeholder: l10n.commonNoDueDate,
            clearLabel: l10n.dateClear,
            min: now,
            max: now.add(const Duration(days: _maxDays)),
            invalid: _fields['deadline'] != null,
            onChanged: (v) => setState(() => _due = v == null ? null : dateText(v)),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final days in _deadlinePresets)
              PresetButton(label: l10n.portInDays(days), active: _due == dateText(DateTime(now.year, now.month, now.day + days)), onTap: () => _setDays(days)),
          ],
        ),
      ],
    );
  }

  Widget _team() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          label: l10n.portVisibility,
          error: _fields['visibility'],
          child: VisibilityPicker(value: _visibility, onChanged: (v) => setState(() => _visibility = v)),
        ),
        const SizedBox(height: 22),
        AppFormField(
          label: l10n.portRolesLabel,
          hint: l10n.portOptional,
          error: _fields['roles'],
          child: AppTextField(
            controller: _role,
            hint: l10n.portRolesPlaceholder,
            invalid: _fields['roles'] != null,
            inputFormatters: [LengthLimitingTextInputFormatter(_maxRoleLength)],
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _addRole(),
            trailing: _role.text.trim().isEmpty ? null : AppIconButton(icon: AppIcons.plus, label: l10n.portRoleAdd, onPressed: _addRole),
          ),
        ),
        if (_roles.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final role in _roles)
                PresetButton(label: role, icon: AppIcons.x, tooltip: l10n.portRoleRemove, onTap: () => setState(() => _roles = [..._roles]..remove(role))),
            ],
          ),
        ],
        const SizedBox(height: 22),
        PortTagField(
          kind: PortTagKind.professions,
          api: _api,
          value: _professions,
          hint: l10n.portOptional,
          error: _fields['profession_ids'],
          onChanged: (v) => setState(() => _professions = v),
        ),
        const SizedBox(height: 22),
        PortTagField(
          kind: PortTagKind.skills,
          api: _api,
          value: _skills,
          hint: l10n.portOptional,
          error: _fields['skill_ids'],
          onChanged: (v) => setState(() => _skills = v),
        ),
      ],
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (var i = 0; i < _stepCount; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: AppDurations.medium,
              height: 5,
              decoration: BoxDecoration(color: i <= step ? c.accent : c.surface4, borderRadius: AppRadius.all(3)),
            ),
          ),
        ],
      ],
    );
  }
}

class _PortPreview extends StatelessWidget {
  const _PortPreview({required this.name, required this.desc, required this.price, required this.due, required this.visibility, required this.roles});

  final String name;
  final String desc;
  final String? price;
  final DateTime? due;
  final String visibility;
  final List<String> roles;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final title = name.isEmpty ? l10n.commonNewPort : name;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.brandMark, c.accent]),
        borderRadius: AppRadius.all(AppRadius.xxl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.portPreview,
            style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: AppColors.white.withValues(alpha: 0.72)),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.h2.copyWith(color: AppColors.white),
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              desc,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppText.body.copyWith(color: AppColors.white.withValues(alpha: 0.82)),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _Fact(icon: portVisibilityIcon(visibility), text: portVisibilityLabel(l10n, visibility)),
              if (price != null) _Fact(icon: AppIcons.dollar, text: price!),
              if (due != null) _Fact(icon: AppIcons.calendar, text: context.formatDate(due)),
              if (roles.isNotEmpty) _Fact(icon: AppIcons.users, text: roles.join(', ')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(icon, size: 14, color: AppColors.white),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.small.copyWith(fontWeight: FontWeight.w500, color: AppColors.white),
        ),
      ),
    ],
  );
}
