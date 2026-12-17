import '../../../core/format/formatters.dart';

int? parseCents(String? value) {
  if (value == null) return null;
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d*))?$').firstMatch(value.trim());
  if (match == null) return null;
  final fraction = (match[3] ?? '').padRight(2, '0').substring(0, 2);
  final cents = int.parse(match[2]!) * 100 + int.parse(fraction);
  return match[1] == '-' ? -cents : cents;
}

String formatCents(int cents) {
  final whole = formatNumber(cents.abs() ~/ 100, 0);
  final fraction = cents.abs() % 100;
  final sign = cents < 0 ? '−' : '';
  return fraction == 0 ? '$sign$whole' : '$sign$whole.${fraction.toString().padLeft(2, '0')}';
}

String moneyText(String? value, String currency) {
  final cents = parseCents(value);
  if (cents == null) return '';
  return '${formatCents(cents)} $currency';
}

int unpaidCents(String? budget, String? paid) {
  final total = parseCents(budget);
  if (total == null) return 0;
  final left = total - (parseCents(paid) ?? 0);
  return left < 0 ? 0 : left;
}

int percentOf(String? part, String? whole) {
  final total = parseCents(whole);
  final value = parseCents(part);
  if (total == null || total <= 0 || value == null) return 0;
  return (value * 100 / total).round().clamp(0, 100);
}

bool hasAmount(String? value) => (parseCents(value) ?? 0) > 0;
