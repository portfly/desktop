import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../tasks/presentation/pick_sheet.dart';
import 'port_labels.dart';

/// Holatni tanlash: "Yakunlangan" bu yerda yo'q — u faqat portni yopish orqali qo'yiladi.
Future<String?> pickPortStatus(BuildContext context, String current) {
  final l10n = context.l10n;
  return pickOne<String>(
    context,
    title: l10n.commonStatus,
    selected: current,
    options: [
      for (final status in portStatuses)
        if (status != 'done')
          PickOption(
            value: status,
            label: portStatusLabel(l10n, status),
            leading: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(color: portStatusColor(status), borderRadius: AppRadius.all(4)),
            ),
          ),
    ],
  );
}
