String isoOfDate(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime? dateOfIso(String? iso) {
  if (iso == null || iso.length < 10) return null;
  final parts = iso.substring(0, 10).split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

DateTime dayOf(DateTime value) => DateTime(value.year, value.month, value.day);

int daysBetween(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime periodStart(String period, DateTime now) {
  final today = dayOf(now);
  return switch (period) {
    'week' => today.subtract(Duration(days: (today.weekday + 6) % 7)),
    'month' => DateTime(today.year, today.month, 1),
    _ => today,
  };
}
