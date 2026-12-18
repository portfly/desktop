import '../api.dart';
import '../args.dart';
import '../context.dart';
import '../term.dart';

const _statuses = {'track': 'On track', 'risk': 'At risk', 'review': 'In review', 'done': 'Completed'};

String _status(Context c, Object? status) {
  final label = _statuses[status] ?? '${status ?? ''}';
  return switch (status) {
    'track' => c.term.green(label),
    'risk' => c.term.yellow(label),
    'done' => c.term.dim(label),
    _ => label,
  };
}

String _role(Json port) => switch (port['role']) {
  'owner' => 'owner',
  'accepted' => port['is_admin'] == true ? 'admin' : 'member',
  null => '',
  final other => '$other',
};

int _count(Json port, String key) => ((port['task_stats'] as Map?)?[key] as num? ?? 0).toInt();

Future<int> listPorts(Context c) async {
  if (c.args.flag('owner') && c.args.flag('member')) throw const CliError.usage('Use either --owner or --member.');
  final search = c.args.option('search');
  final query = {
    'role': c.args.flag('owner') ? 'owner' : c.args.flag('member') ? 'member' : 'team',
    if (c.args.flag('closed')) 'closed': 'true' else if (!c.args.flag('all')) 'closed': 'false',
    'search': ?search,
  };
  final ports = await (await c.api()).list('/ports/', query, c.args.number('limit'));
  if (c.term.json) {
    c.term.printJson(ports);
    return 0;
  }
  if (ports.isEmpty) {
    c.term.line(c.args.flag('closed') ? 'No completed ports.' : 'No ports yet.');
    return 0;
  }
  final rows = [
    for (final p in ports)
      [
        '${p['uid']}',
        oneLine(p['name']),
        _role(p),
        _statuses[p['status']] ?? '${p['status']}',
        '${_count(p, 'todo') + _count(p, 'progress') + _count(p, 'review')}',
        '${_count(p, 'done')}',
      ],
  ];
  c.term.table(rows, header: ['UID', 'NAME', 'ROLE', 'STATUS', 'OPEN', 'DONE'], flex: 1, styles: [
    c.term.dim,
    null,
    null,
    (s) => _status(c, _statuses.entries.firstWhere((e) => e.value == s, orElse: () => MapEntry(s, s)).key),
  ]);
  return 0;
}

Future<int> showPort(Context c) async {
  final ref = c.args.require(0, 'port, e.g. portfly port "My project"');
  final found = await c.port(ref);
  final port = await (await c.api()).one('/ports/${found['uid']}/');
  if (c.term.json) {
    c.term.printJson(port);
    return 0;
  }
  final t = c.term;
  final owner = port['owner'] is Map ? port['owner'] as Map : const {};
  final budget = port['budget'];
  final stats = [
    for (final (key, label) in [('progress', 'in progress'), ('review', 'in review'), ('todo', 'to do'), ('done', 'done'), ('backlog', 'backlog')])
      if (_count(port, key) > 0) '${_count(port, key)} $label',
  ];
  final deadline = parseTime(port['deadline']);
  t.line(t.bold(oneLine(port['name'])));
  t.line();
  t.fields([
    ('UID', '${port['uid']}'),
    ('Status', _status(c, port['status'])),
    ('Your role', _role(port)),
    ('Visibility', '${port['visibility'] ?? ''}'),
    ('Owner', owner.isEmpty ? '' : '${oneLine(owner['full_name'])} ${t.dim('@${owner['username']}')}'),
    ('Budget', budget == null ? '' : '\$$budget · paid \$${port['paid_amount']}${port['payment_verified'] == true ? t.green(' · payment verified') : ''}'),
    ('Deadline', deadline == null ? '' : date(deadline)),
    ('Tasks', stats.isEmpty ? t.dim('none') : stats.join(' · ')),
    ('Hiring', port['is_hiring'] == true ? 'open to applications' : ''),
    ('Link', c.portLink(port['uid'])),
  ]);
  final desc = '${port['desc'] ?? ''}'.trim();
  if (desc.isNotEmpty) {
    t.line();
    t.line(desc);
  }
  final team = (port['team'] as List? ?? const []).whereType<Map>().toList();
  if (team.isNotEmpty) {
    t.line();
    t.line(t.bold('Team (${team.length})'));
    t.table([
      for (final m in team)
        ['@${(m['user'] as Map?)?['username'] ?? ''}', oneLine((m['user'] as Map?)?['full_name']), oneLine(m['title'])],
    ], flex: 1, styles: [null, null, t.dim]);
  }
  return 0;
}

const _memberStatuses = {
  'accepted': 'member',
  'request': 'join request',
  'invited': 'invited',
  'candidate': 'candidate',
  'rejected': 'declined',
};

Future<int> listMembers(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final members = await (await c.api()).list('/ports/members/', {'port': '${port['id']}'}, c.args.number('limit'));
  if (c.term.json) {
    c.term.printJson(members);
    return 0;
  }
  final owner = port['owner'] is Map ? port['owner'] as Map : const {};
  final rows = [
    if (owner.isNotEmpty) ['@${owner['username']}', oneLine(owner['full_name']), 'Owner', 'owner'],
    for (final m in members)
      [
        '@${(m['user'] as Map?)?['username'] ?? ''}',
        oneLine((m['user'] as Map?)?['full_name']),
        oneLine(m['title']),
        '${_memberStatuses[m['status']] ?? m['status']}${m['is_admin'] == true ? ', admin' : ''}',
      ],
  ];
  c.term.table(rows, header: ['USER', 'NAME', 'ROLE', 'STATUS'], flex: 1);
  return 0;
}

Future<int> listDocuments(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final search = c.args.option('search');
  final docs = await (await c.api()).list('/ports/documents/', {'port': '${port['id']}', 'search': ?search}, c.args.number('limit'));
  if (c.term.json) {
    c.term.printJson(docs);
    return 0;
  }
  if (docs.isEmpty) {
    c.term.line('No documents in ${oneLine(port['name'])}.');
    return 0;
  }
  c.term.table([
    for (final d in docs) ['#${d['key']}', oneLine(d['name']), size(d['size'] as num?), ago(d['created_at'])],
  ], header: ['KEY', 'NAME', 'SIZE', 'ADDED'], flex: 1, styles: [null, null, c.term.dim, c.term.dim]);
  return 0;
}
