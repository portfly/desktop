enum PlanFormat { count, bytes, days, flag }

class PlanRow {
  const PlanRow(this.key, [this.format = PlanFormat.count]);

  final String key;
  final PlanFormat format;
}

const compareRows = [
  PlanRow('max_active_ports'),
  PlanRow('daily_ports'),
  PlanRow('port_max_members'),
  PlanRow('storage_bytes', PlanFormat.bytes),
  PlanRow('daily_invites'),
  PlanRow('daily_requests'),
  PlanRow('open_requests'),
  PlanRow('portfolio_max_projects'),
  PlanRow('portfolio_project_max_photos'),
  PlanRow('portfolio_max_featured'),
  PlanRow('portfolio_max_skills'),
  PlanRow('portfolio_analytics_days', PlanFormat.days),
  PlanRow('portfolio_analytics_sources', PlanFormat.flag),
];

const usageKeys = [
  'storage_bytes',
  'max_active_ports',
  'daily_ports',
  'daily_requests',
  'open_requests',
  'daily_invites',
  'portfolio_max_projects',
  'portfolio_max_skills',
];

String formatBytes(num bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = value >= 10 || value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);
  return '$text ${units[unit]}';
}
