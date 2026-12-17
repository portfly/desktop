import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/selection.dart';
import '../../../l10n/l10n.dart';

class PickOption<T> {
  const PickOption({required this.value, required this.label, this.hint, this.leading});

  final T value;
  final String label;
  final String? hint;
  final Widget? leading;
}

class PickerButton extends StatelessWidget {
  const PickerButton({
    super.key,
    required this.text,
    required this.onTap,
    this.placeholder = false,
    this.icon,
    this.leading,
    this.height = 44,
    this.dense = false,
  });

  final String text;
  final VoidCallback? onTap;
  final bool placeholder;
  final AppIcons? icon;
  final Widget? leading;
  final double height;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: Pressable(
        onTap: onTap,
        semanticLabel: text,
        builder: (context, s) => AnimatedContainer(
          duration: AppDurations.fast,
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 14, vertical: 6),
          decoration: BoxDecoration(
            color: s.active ? c.surface3 : c.surface2,
            borderRadius: AppRadius.all(AppRadius.lg),
            border: Border.all(color: s.focused ? c.accent : c.border, width: 1.5),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: dense ? 6 : 10),
              ] else if (icon != null) ...[
                AppIcon(icon!, size: 18, strokeWidth: 1.8, color: c.textFaint),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyLg.copyWith(fontSize: dense ? 14 : 16, color: placeholder ? c.textFaint : c.text),
                ),
              ),
              SizedBox(width: dense ? 4 : 8),
              AppIcon(AppIcons.chevronDown, size: 16, strokeWidth: 1.8, color: c.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}

Future<T?> pickOne<T>(BuildContext context, {required String title, required List<PickOption<T>> options, T? selected}) {
  return showAppModal<T>(
    context,
    size: ModalSize.sm,
    builder: (ctx) => AppModal(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in options) ...[
            SelectTile(title: o.label, hint: o.hint, selected: o.value == selected, trailing: o.leading, onTap: () => Navigator.pop(ctx, o.value)),
            const SizedBox(height: 8),
          ],
        ],
      ),
    ),
  );
}

Future<List<T>?> pickMany<T>(BuildContext context, {required String title, required List<PickOption<T>> options, required List<T> selected}) {
  return showAppModal<List<T>>(
    context,
    size: ModalSize.sm,
    builder: (ctx) => _PickMany<T>(title: title, options: options, selected: selected),
  );
}

class _PickMany<T> extends StatefulWidget {
  const _PickMany({required this.title, required this.options, required this.selected});

  final String title;
  final List<PickOption<T>> options;
  final List<T> selected;

  @override
  State<_PickMany<T>> createState() => _PickManyState<T>();
}

class _PickManyState<T> extends State<_PickMany<T>> {
  late final Set<T> _chosen = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return AppModal(
      title: widget.title,
      footer: ModalActions(
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
          AppButton.primary(
            label: l10n.taskDone,
            onPressed: () => Navigator.pop(context, [
              for (final o in widget.options)
                if (_chosen.contains(o.value)) o.value,
            ]),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in widget.options) ...[
            SelectTile(
              title: o.label,
              hint: o.hint,
              selected: _chosen.contains(o.value),
              trailing: _chosen.contains(o.value) ? AppIcon(AppIcons.check, size: 18, strokeWidth: 2.2, color: c.accentSoft) : o.leading,
              onTap: () => setState(() => _chosen.contains(o.value) ? _chosen.remove(o.value) : _chosen.add(o.value)),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
