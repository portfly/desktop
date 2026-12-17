import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format/dates.dart';
import '../../../app/app_services.dart';
import '../../../core/config/app_config.dart';
import '../../../core/format/formatters.dart';
import '../../../l10n/l10n.dart';

String fileSizeLabel(AppLocalizations l10n, int bytes) {
  if (bytes < 1024) return l10n.chatSizeBytes('$bytes');
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < 2) {
    value /= 1024;
    unit++;
  }
  final text = value < 10 ? formatNumber(value, 1) : formatNumber(value.roundToDouble(), 0);
  return switch (unit) {
    0 => l10n.chatSizeKb(text),
    1 => l10n.chatSizeMb(text),
    _ => l10n.chatSizeGb(text),
  };
}

String dayLabel(BuildContext context, DateTime value) {
  final l10n = context.l10n;
  final d = value.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return l10n.dateToday;
  if (diff == 1) return l10n.commonYesterday;
  final locale = Localizations.localeOf(context).languageCode;
  return d.year == now.year ? dateFormat(locale, 'MMMEd').format(d) : DateFormat.yMMMEd(locale).format(d);
}

bool sameDay(DateTime a, DateTime b) {
  final x = a.toLocal();
  final y = b.toLocal();
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

String absoluteUrl(String path) => path.startsWith('http') ? path : '${AppConfig.apiUrl}$path';

Map<String, String> authHeaders(BuildContext context) {
  final token = AppServicesScope.of(context).auth.accessToken;
  return token == null ? const {} : {'Authorization': 'Bearer $token'};
}
