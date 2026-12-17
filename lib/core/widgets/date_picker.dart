import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../format/dates.dart';
import '../icons/app_icon.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';
import 'app_modal.dart';
import 'pressable.dart';
import 'sheet_select.dart';

typedef DatePick = ({DateTime? value});

Future<DatePick?> showDatePickerSheet(
  BuildContext context, {
  required String title,
  DateTime? initial,
  DateTime? min,
  DateTime? max,
  DateTime? opensAt,
  String? clearLabel,
  bool showToday = false,
}) => showAppModal<DatePick>(
  context,
  size: ModalSize.sm,
  builder: (_) => _DateSheet(title: title, initial: initial, min: min, max: max, opensAt: opensAt, clearLabel: clearLabel, showToday: showToday),
);

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.placeholder,
    this.clearLabel,
    this.min,
    this.max,
    this.invalid = false,
    this.enabled = true,
  });

  final String title;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String placeholder;
  final String? clearLabel;
  final DateTime? min;
  final DateTime? max;
  final bool invalid;
  final bool enabled;

  @override
  Widget build(BuildContext context) => FieldTile(
    text: value == null ? null : context.formatDate(value),
    placeholder: placeholder,
    icon: AppIcons.calendar,
    invalid: invalid,
    onTap: !enabled
        ? null
        : () async {
            final pick = await showDatePickerSheet(context, title: title, initial: value, min: min, max: max, clearLabel: clearLabel);
            if (pick != null) onChanged(pick.value);
          },
  );
}

class _DateSheet extends StatefulWidget {
  const _DateSheet({
    required this.title,
    required this.initial,
    required this.min,
    required this.max,
    required this.opensAt,
    required this.clearLabel,
    required this.showToday,
  });

  final String title;
  final DateTime? initial;
  final DateTime? min;
  final DateTime? max;
  final DateTime? opensAt;
  final String? clearLabel;
  final bool showToday;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late DateTime _month;
  late final ScrollController _scroll;
  bool _years = false;

  DateTime get _first => DateUtils.dateOnly(widget.min ?? DateTime(1950));
  DateTime get _last => DateUtils.dateOnly(widget.max ?? DateTime(DateTime.now().year + 10, 12, 31));

  @override
  void initState() {
    super.initState();
    final start = widget.initial ?? widget.opensAt ?? DateTime.now();
    final clamped = start.isBefore(_first) ? _first : (start.isAfter(_last) ? _last : start);
    _month = DateTime(clamped.year, clamped.month);
    final row = (_last.year - _month.year).clamp(0, _last.year - _first.year) ~/ 3;
    _scroll = ScrollController(initialScrollOffset: (row * 52.0 - 104).clamp(0, double.infinity));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _allowed(DateTime day) => !day.isBefore(_first) && !day.isAfter(_last);

  void _shift(int months) => setState(() => _month = DateTime(_month.year, _month.month + months));

  bool get _canPrev => _month.isAfter(DateTime(_first.year, _first.month));
  bool get _canNext => _month.isBefore(DateTime(_last.year, _last.month));

  void _pick(DateTime? date) => Navigator.pop<DatePick>(context, (value: date));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final today = DateUtils.dateOnly(DateTime.now());
    final clear = widget.clearLabel == null ? null : AppButton.ghost(label: widget.clearLabel!, onPressed: () => _pick(null));
    final todayButton = widget.showToday ? AppButton(label: l10n.dateToday, onPressed: _allowed(today) ? () => _pick(today) : null) : null;
    final header = Row(
      children: [
        _NavButton(icon: AppIcons.chevronLeft, label: l10n.datePreviousMonth, enabled: !_years && _canPrev, onTap: () => _shift(-1)),
        Expanded(
          child: Pressable(
            onTap: () => setState(() => _years = !_years),
            semanticLabel: dateFormat(locale, 'yMMMM').format(_month),
            builder: (context, s) => Container(
              height: 44,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      dateFormat(locale, 'yMMMM').format(_month),
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyLg.copyWith(fontWeight: FontWeight.w700, color: s.active ? c.accentSoft : c.textStrong),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AppIcon(_years ? AppIcons.chevronUp : AppIcons.chevronDown, size: 15, strokeWidth: 2, color: c.textMuted),
                ],
              ),
            ),
          ),
        ),
        _NavButton(icon: AppIcons.chevronRight, label: l10n.dateNextMonth, enabled: !_years && _canNext, onTap: () => _shift(1)),
      ],
    );
    return AppModal(
      title: widget.title,
      footer: clear == null && todayButton == null ? null : ModalActions(leading: todayButton == null ? null : clear, children: [todayButton ?? clear!]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, const SizedBox(height: 8), if (_years) _yearGrid(context) else _dayGrid(context, locale, today)],
      ),
    );
  }

  Widget _yearGrid(BuildContext context) {
    final c = context.colors;
    final years = [for (var y = _last.year; y >= _first.year; y--) y];
    final selected = widget.initial?.year ?? _month.year;
    return SizedBox(
      height: 264,
      child: GridView.builder(
        controller: _scroll,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisExtent: 44, mainAxisSpacing: 8, crossAxisSpacing: 8),
        itemCount: years.length,
        itemBuilder: (context, i) {
          final year = years[i];
          final on = year == _month.year;
          return Pressable(
            onTap: () => setState(() {
              _month = DateTime(year, _month.month);
              _years = false;
            }),
            selected: on,
            builder: (context, s) => Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? c.accentTint : (s.active ? c.surface3 : c.surface2), borderRadius: AppRadius.all(AppRadius.md)),
              child: Text(
                '$year',
                style: AppText.body.copyWith(fontWeight: year == selected || on ? FontWeight.w700 : FontWeight.w500, color: on ? c.accentSoft : c.text),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dayGrid(BuildContext context, String locale, DateTime today) {
    final c = context.colors;
    final firstDow = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final lead = (DateTime(_month.year, _month.month).weekday % 7 - firstDow + 7) % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final rows = ((lead + days) / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: SizedBox(
                  height: 28,
                  child: Center(
                    child: Text(
                      dateFormat(locale, 'E').format(DateTime(2024, 1, 7 + firstDow + i)),
                      style: AppText.small.copyWith(color: c.textFaint, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (var r = 0; r < rows; r++)
          Row(children: [for (var col = 0; col < 7; col++) Expanded(child: _cell(context, locale, r * 7 + col - lead + 1, days, today))]),
      ],
    );
  }

  Widget _cell(BuildContext context, String locale, int day, int days, DateTime today) {
    final c = context.colors;
    if (day < 1 || day > days) return const SizedBox(height: 44);
    final date = DateTime(_month.year, _month.month, day);
    final enabled = _allowed(date);
    final initial = widget.initial;
    final on = initial != null && DateUtils.isSameDay(initial, date);
    final isToday = DateUtils.isSameDay(today, date);
    return Pressable(
      onTap: enabled ? () => _pick(date) : null,
      selected: on,
      semanticLabel: dateFormat(locale, 'yMMMMd').format(date),
      builder: (context, s) => Container(
        height: 44,
        margin: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? c.accent : (s.active ? c.surface2 : null),
          borderRadius: AppRadius.all(AppRadius.md),
          border: isToday && !on ? Border.all(color: c.accentLine) : null,
        ),
        child: Text(
          '$day',
          style: AppText.body.copyWith(
            fontWeight: on ? FontWeight.w700 : FontWeight.w500,
            color: on ? AppColors.white : (enabled ? c.text : c.textFaint.withValues(alpha: 0.4)),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.label, required this.enabled, required this.onTap});

  final AppIcons icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : 0.35,
    child: Pressable(
      onTap: enabled ? onTap : null,
      semanticLabel: label,
      builder: (context, s) => Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: s.active ? context.colors.surface2 : null, borderRadius: AppRadius.all(AppRadius.md)),
        child: AppIcon(icon, size: 18, strokeWidth: 2, color: context.colors.textMuted),
      ),
    ),
  );
}
