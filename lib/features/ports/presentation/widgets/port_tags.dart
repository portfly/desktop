import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/icons/app_icon.dart';
import '../../../../core/network/error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../core/widgets/selection.dart';
import '../../../../l10n/l10n.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';

const _searchDelay = Duration(milliseconds: 250);
const _resultsMaxHeight = 220.0;

enum PortTagKind {
  professions(3),
  skills(15);

  const PortTagKind(this.max);

  final int max;

  String label(AppLocalizations l10n) => this == professions ? l10n.portProfessions : l10n.portSkills;
  String placeholder(AppLocalizations l10n) => this == professions ? l10n.portProfessionsSearch : l10n.portSkillsSearch;
  String limit(AppLocalizations l10n) => this == professions ? l10n.portProfessionsLimit('$max') : l10n.portSkillsLimit('$max');
  String empty(AppLocalizations l10n, String query) => this == professions ? l10n.portProfessionsEmpty(query) : l10n.portSkillsEmpty(query);
  Future<List<PortTag>> search(PortsApi api, String query) => this == professions ? api.professions(query) : api.skills(query);
}

class PortTags extends StatelessWidget {
  const PortTags(this.labels, {super.key});

  final Iterable<String> labels;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [for (final label in labels) StatusBadge(label: label, tone: BadgeTone.accent)],
  );
}

class PortTagField extends StatefulWidget {
  const PortTagField({
    super.key,
    required this.kind,
    required this.api,
    required this.value,
    required this.onChanged,
    this.hint,
    this.error,
    this.enabled = true,
  });

  final PortTagKind kind;
  final PortsApi api;
  final List<PortTag> value;
  final ValueChanged<List<PortTag>> onChanged;
  final String? hint;
  final String? error;
  final bool enabled;

  @override
  State<PortTagField> createState() => _PortTagFieldState();
}

class _PortTagFieldState extends State<PortTagField> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _resultsKey = GlobalKey();
  Timer? _timer;
  List<PortTag>? _found;
  Object? _failure;

  String get _query => _text.text.trim();

  bool get _full => widget.value.length >= widget.kind.max;

  List<PortTag> get _options {
    final taken = {for (final tag in widget.value) tag.id};
    return [
      for (final tag in _found ?? const <PortTag>[])
        if (!taken.contains(tag.id)) tag,
    ];
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _timer?.cancel();
    setState(() {
      _found = null;
      _failure = null;
    });
    if (_query.isNotEmpty) _timer = Timer(_searchDelay, _search);
  }

  Future<void> _search() async {
    final query = _query;
    List<PortTag>? found;
    Object? failure;
    try {
      found = await widget.kind.search(widget.api, query);
    } catch (e) {
      failure = e;
    }
    if (!mounted || query != _query) return;
    setState(() {
      _found = found;
      _failure = failure;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    final results = _resultsKey.currentContext;
    if (results == null || !results.mounted) return;
    Scrollable.ensureVisible(results, duration: AppDurations.medium, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
  }

  void _pick(PortTag tag) {
    _timer?.cancel();
    _text.clear();
    setState(() => _found = null);
    final next = [...widget.value, tag];
    widget.onChanged(next);
    if (next.length < widget.kind.max) _focus.requestFocus();
  }

  void _submit() {
    final first = _options.firstOrNull;
    if (first == null) {
      _focus.requestFocus();
    } else {
      _pick(first);
    }
  }

  void _remove(PortTag tag) => widget.onChanged([
    for (final t in widget.value)
      if (t.id != tag.id) t,
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final kind = widget.kind;
    if (!widget.enabled) {
      return AppFormField(
        label: kind.label(l10n),
        child: widget.value.isEmpty ? Text(l10n.commonNotSet, style: AppText.body.copyWith(color: c.textMuted)) : PortTags(widget.value.map((tag) => tag.name)),
      );
    }
    return AppFormField(
      label: kind.label(l10n),
      hint: widget.hint,
      error: widget.error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _text,
            focusNode: _focus,
            icon: AppIcons.search,
            readOnly: _full,
            hint: _full ? kind.limit(l10n) : (widget.value.isEmpty ? kind.placeholder(l10n) : l10n.portTagsAddMore),
            invalid: widget.error != null,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: _onChanged,
            onSubmitted: (_) => _submit(),
          ),
          if (_found != null || _failure != null) ...[const SizedBox(height: 6), _results(l10n, c)],
          if (widget.value.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in widget.value)
                  PresetButton(label: tag.name, icon: AppIcons.x, tooltip: l10n.portTagRemove(tag.name), onTap: () => _remove(tag)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _results(AppLocalizations l10n, AppColors c) {
    final options = _options;
    return Container(
      key: _resultsKey,
      constraints: const BoxConstraints(maxHeight: _resultsMaxHeight),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.lg),
        border: Border.all(color: c.border),
      ),
      child: options.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Text(
                _failure == null ? widget.kind.empty(l10n, _query) : errorText(l10n, _failure),
                style: AppText.caption.copyWith(color: _failure == null ? c.textMuted : c.dangerText),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final tag in options)
                    Pressable(
                      onTap: () => _pick(tag),
                      semanticLabel: tag.name,
                      builder: (context, state) => Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        alignment: AlignmentDirectional.centerStart,
                        color: state.active ? c.surface2 : Colors.transparent,
                        child: Text(tag.name, style: AppText.body.copyWith(color: c.text)),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
