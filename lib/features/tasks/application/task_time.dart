import '../../../l10n/l10n.dart';

String spentLabel(AppLocalizations l10n, int seconds) {
  var rest = seconds < 0 ? 0 : seconds;
  final years = rest ~/ 31536000;
  rest %= 31536000;
  final months = rest ~/ 2592000;
  rest %= 2592000;
  final days = rest ~/ 86400;
  rest %= 86400;
  final hours = rest ~/ 3600;
  rest %= 3600;
  final parts = <(int, String Function(String))>[
    (years, l10n.taskSpentYears),
    (months, l10n.taskSpentMonths),
    (days, l10n.taskSpentDays),
    (hours, l10n.taskSpentHours),
    (rest ~/ 60, l10n.taskSpentMinutes),
    (rest % 60, l10n.taskSpentSeconds),
  ];
  final first = parts.indexWhere((part) => part.$1 > 0);
  if (first < 0) return l10n.taskSpentSeconds('0');
  return [
    for (final (value, label) in parts.skip(first).take(3))
      if (value > 0) label('$value'),
  ].join(' ');
}

String stopwatchLabel(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600;
  final m = (s ~/ 60) % 60;
  final sec = s % 60;
  return '$h:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}
