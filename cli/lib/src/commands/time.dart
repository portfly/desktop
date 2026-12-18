import '../api.dart';
import '../context.dart';
import '../term.dart';

Future<Map<String, String>> _filters(Context c) async {
  final port = await c.portOption();
  final userRef = c.args.option('user');
  final taskRef = c.args.option('task');
  final (since, until) = window(c.args);
  return {
    'port': ?port?['id']?.toString(),
    if (userRef != null) 'user': '${await c.user(userRef, port)}',
    if (taskRef != null) 'task': '${(await c.task(taskRef))['id']}',
    'since': ?since,
    'until': ?until,
  };
}

String _range(Context c) {
  final a = c.args;
  if (a.flag('today')) return 'Today';
  if (a.flag('week')) return 'This week';
  if (a.flag('month')) return 'This month';
  final since = a.option('since');
  final until = a.option('until');
  if (since == null && until == null) return 'All time';
  return '${since ?? '…'} – ${until ?? 'now'}';
}

Future<int> timeSummary(Context c) async {
  final summary = await (await c.api()).one('/ports/timers/summary/', await _filters(c));
  if (c.term.json) {
    c.term.printJson(summary);
    return 0;
  }
  final t = c.term;
  t.line('${t.bold(duration(summary['total'] as num?))}  ${t.dim(_range(c))}');
  final users = (summary['users'] as List? ?? const []).whereType<Map>().toList();
  final tasks = (summary['tasks'] as List? ?? const []).whereType<Map>().toList();
  if (users.isEmpty && tasks.isEmpty) {
    t.line(t.dim('No time tracked.'));
    return 0;
  }
  if (users.isNotEmpty) {
    t.line();
    t.line(t.bold('By person'));
    t.table([
      for (final u in users)
        [
          oneLine((u['user'] as Map?)?['full_name']),
          '@${(u['user'] as Map?)?['username'] ?? ''}',
          duration(u['seconds'] as num?),
          u['running'] == true ? '▶' : '',
        ],
    ], flex: 0, styles: [null, t.dim, null, t.green]);
  }
  if (tasks.isNotEmpty) {
    final limit = c.args.number('limit') ?? 15;
    t.line();
    t.line(t.bold('By task'));
    t.table([
      for (final item in tasks.take(limit))
        ['#${(item['task'] as Map?)?['key'] ?? ''}', oneLine((item['task'] as Map?)?['title']), duration(item['seconds'] as num?)],
    ], flex: 1);
    if (tasks.length > limit) t.line(t.dim('  … ${tasks.length - limit} more (--limit)'));
  }
  return 0;
}

Future<int> timeLog(Context c) async {
  final entries = await (await c.api()).list('/ports/timers/', await _filters(c), c.args.number('limit') ?? 30);
  if (c.term.json) {
    c.term.printJson(entries);
    return 0;
  }
  if (entries.isEmpty) {
    c.term.line('No time entries.');
    return 0;
  }
  final t = c.term;
  t.table([
    for (final Json e in entries)
      [
        switch (parseTime(e['started_at'])) { final s? => '${date(s)} ${clock(s)}', null => '' },
        '${duration(e['seconds'] as num?)}${e['is_running'] == true ? ' ▶' : ''}',
        '#${e['task_key'] ?? ''}',
        oneLine(e['task_title']),
        '@${(e['user'] as Map?)?['username'] ?? ''}',
      ],
  ], header: ['STARTED', 'TIME', 'TASK', 'TITLE', 'USER'], flex: 3, styles: [t.dim, null, null, null, t.dim]);
  return 0;
}
