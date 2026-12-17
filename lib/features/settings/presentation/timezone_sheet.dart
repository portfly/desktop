import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/selection.dart';
import '../../../l10n/l10n.dart';
import '../data/timezones.dart';

Future<String?> showTimezoneSheet(BuildContext context, {required String current}) => showAppModal<String>(
  context,
  size: ModalSize.sm,
  builder: (_) => TimezoneSheet(current: current),
);

class TimezoneSheet extends StatefulWidget {
  const TimezoneSheet({super.key, required this.current});

  final String current;

  @override
  State<TimezoneSheet> createState() => _TimezoneSheetState();
}

class _TimezoneSheetState extends State<TimezoneSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final needle = _query.trim().toLowerCase().replaceAll(' ', '_');
    final names = [
      if (widget.current.isNotEmpty && !timezoneNames.contains(widget.current)) widget.current,
      ...timezoneNames,
    ].where((n) => needle.isEmpty || n.toLowerCase().contains(needle)).toList();
    final height = (MediaQuery.sizeOf(context).height * 0.6).clamp(240.0, 520.0);
    return AppModal(
      title: l10n.settingsTimezone,
      scrollable: false,
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            AppTextField(hint: l10n.search, icon: AppIcons.search, autocorrect: false, onChanged: (v) => setState(() => _query = v)),
            const SizedBox(height: 10),
            Expanded(
              child: names.isEmpty
                  ? Center(child: Text(l10n.settingsNothingFound))
                  : ListView.separated(
                      itemCount: names.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, i) => SelectTile(
                        title: names[i].replaceAll('_', ' '),
                        selected: names[i] == widget.current,
                        singleLine: true,
                        onTap: () => Navigator.of(context).pop(names[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
