import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../layout/breakpoints.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_modal.dart';
import 'app_text_field.dart';
import 'pressable.dart';
import 'selection.dart';

class PickResult<T> {
  const PickResult(this.value);

  final T value;
}

class FieldTile extends StatelessWidget {
  const FieldTile({super.key, required this.text, required this.placeholder, required this.onTap, this.invalid = false, this.icon = AppIcons.chevronDown});

  final String? text;
  final String placeholder;
  final VoidCallback? onTap;
  final bool invalid;
  final AppIcons icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = text != null && text!.isNotEmpty;
    return Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: Pressable(
        onTap: onTap,
        semanticLabel: filled ? text : placeholder,
        builder: (context, s) => Container(
          height: context.tap(44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: s.active ? c.surface3 : c.surface2,
            borderRadius: AppRadius.all(AppRadius.lg),
            border: Border.all(color: invalid ? c.danger : (s.focused ? c.accent : c.border), width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  filled ? text! : placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyLg.copyWith(color: filled ? c.text : c.textFaint),
                ),
              ),
              const SizedBox(width: 8),
              AppIcon(icon, size: 16, strokeWidth: 1.8, color: c.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}

Future<PickResult<T?>?> showSelectSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required List<ChoiceOption<T>> options,
  required T? value,
  String? noneLabel,
  bool searchable = false,
}) => showAppModal<PickResult<T?>>(
  context,
  size: ModalSize.sm,
  builder: (ctx) => _SelectSheet<T>(title: title, options: options, value: value, noneLabel: noneLabel, searchable: searchable),
);

class SheetSelect<T extends Object> extends StatelessWidget {
  const SheetSelect({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.placeholder,
    this.noneLabel,
    this.searchable = false,
    this.invalid = false,
  });

  final String title;
  final List<ChoiceOption<T>> options;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String placeholder;
  final String? noneLabel;
  final bool searchable;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.value == value).firstOrNull;
    return FieldTile(
      text: current?.label,
      placeholder: placeholder,
      invalid: invalid,
      onTap: () async {
        final result = await showSelectSheet<T>(context, title: title, options: options, value: value, noneLabel: noneLabel, searchable: searchable);
        if (result != null) onChanged(result.value);
      },
    );
  }
}

class _SelectSheet<T extends Object> extends StatefulWidget {
  const _SelectSheet({required this.title, required this.options, required this.value, required this.noneLabel, required this.searchable});

  final String title;
  final List<ChoiceOption<T>> options;
  final T? value;
  final String? noneLabel;
  final bool searchable;

  @override
  State<_SelectSheet<T>> createState() => _SelectSheetState<T>();
}

class _SelectSheetState<T extends Object> extends State<_SelectSheet<T>> {
  String _query = '';

  Widget _tile(BuildContext context, String label, T? value, bool selected, {AppIcons? icon}) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: SelectTile(
        title: label,
        icon: icon,
        selected: selected,
        trailing: selected ? AppIcon(AppIcons.check, size: 18, strokeWidth: 2.2, color: c.accentSoft) : null,
        onTap: () => Navigator.pop(context, PickResult<T?>(value)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final o in widget.options)
        if (query.isEmpty || o.label.toLowerCase().contains(query)) o,
    ];
    final tiles = [
      if (widget.noneLabel != null && query.isEmpty) _tile(context, widget.noneLabel!, null, widget.value == null),
      for (final o in shown) _tile(context, o.label, o.value, o.value == widget.value, icon: o.icon),
    ];
    if (!widget.searchable) {
      return AppModal(
        title: widget.title,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: tiles),
      );
    }
    final height = MediaQuery.sizeOf(context).height * 0.5;
    return AppModal(
      title: widget.title,
      scrollable: false,
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(hint: l10n.search, icon: AppIcons.search, onChanged: (v) => setState(() => _query = v)),
            const SizedBox(height: 12),
            Expanded(child: ListView(children: tiles)),
          ],
        ),
      ),
    );
  }
}
