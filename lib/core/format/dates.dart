import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';

final _formats = <String, DateFormat>{};

/// Til va shablon bo'yicha bitta DateFormat: ro'yxat qatorlarida har safar yangisi yaratilmaydi.
DateFormat dateFormat(String locale, String skeleton, {bool withTime = false}) =>
    _formats['$locale|$skeleton|$withTime'] ??= withTime ? (DateFormat(skeleton, locale)..add_Hm()) : DateFormat(skeleton, locale);

extension DateFormatting on BuildContext {
  String get _locale => Localizations.localeOf(this).languageCode;

  String formatDate(DateTime? value) => value == null ? '' : dateFormat(_locale, 'yMMMd').format(value.toLocal());

  String formatDateTime(DateTime? value) => value == null ? '' : dateFormat(_locale, 'yMMMd', withTime: true).format(value.toLocal());

  String formatTime(DateTime? value) => value == null ? '' : dateFormat(_locale, 'Hm').format(value.toLocal());

  /// "5 daqiqa oldin"; bir haftadan eski sana to'liq yoziladi.
  String timeAgo(DateTime? value) {
    if (value == null) return '';
    final diff = DateTime.now().difference(value);
    if (diff.inMinutes < 1) return l10n.justNow;
    if (diff.inHours < 1) return l10n.minutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return l10n.hoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.daysAgo(diff.inDays);
    return formatDate(value);
  }
}
