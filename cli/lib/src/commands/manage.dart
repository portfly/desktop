import '../api.dart';
import '../args.dart';
import '../context.dart';
import '../term.dart';

const visibilities = {'private', 'link', 'public'};
const portStatuses = {'track', 'risk', 'review'};

Future<Map<String, Object?>> _portBody(Context c, {required bool create}) async {
  final a = c.args;
  if (a.flag('hiring') && a.flag('not-hiring')) throw const CliError.usage('Use either --hiring or --not-hiring.');
  final budget = a.option('budget');
  final deadline = a.option('deadline');
  final roles = a.option('roles');
  final name = create ? a.rest(0) : a.option('name');
  if (budget != null && budget != 'none' && !RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(budget)) {
    throw const CliError.usage('--budget must be an amount in USD, e.g. 500 or 499.50 ("none" removes it).');
  }
  if (deadline != null && deadline != 'none' && !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(deadline)) {
    throw const CliError.usage('--deadline must be a date like 2027-01-31 ("none" removes it).');
  }
  return {
    if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
    if (a.option('desc') != null) 'desc': a.option('desc') == '' ? '' : await c.text(a.option('desc'), 'description'),
    if (budget != null) 'budget': budget == 'none' ? null : budget,
    if (deadline != null) 'deadline': deadline == 'none' ? null : deadline,
    'visibility': ?c.choice('visibility', visibilities),
    'status': ?c.choice('status', portStatuses),
    if (a.flag('hiring')) 'is_hiring': true,
    if (a.flag('not-hiring')) 'is_hiring': false,
    if (roles != null) 'roles': [for (final r in roles.split(',')) if (r.trim().isNotEmpty) r.trim()],
  };
}

int _portSaved(Context c, Object? saved, String verb) {
  final port = saved is Map ? Json.from(saved) : <String, Object?>{};
  if (c.term.json) {
    c.term.printJson(port);
    return 0;
  }
  c.term.line('$verb ${c.term.bold(oneLine(port['name']))} ${c.term.dim('(${port['uid']})')}');
  c.term.line(c.term.dim(c.portLink(port['uid'])));
  if (port['role'] == 'owner' && port['budget'] != null && port['payment_verified'] != true) {
    c.term.line(c.term.yellow('The price is not paid yet. Pay it on the website: ${c.portLink(port['uid'])}/settings'));
  }
  return 0;
}

Future<int> addPort(Context c) async {
  final body = await _portBody(c, create: true);
  if (body['name'] == null) throw const CliError.usage('Missing port name.');
  final saved = await (await c.api()).post('/ports/', {'visibility': 'private', ...body});
  return _portSaved(c, saved, 'Created');
}

Future<int> editPort(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final body = await _portBody(c, create: false);
  if (body.isEmpty) throw const CliError.usage('Nothing to change. See: portfly port edit --help');
  final saved = await (await c.api()).patch('/ports/${port['uid']}/', body);
  return _portSaved(c, saved, 'Updated');
}

Future<Json> _member(Context c, Json port, String ref) async {
  final name = ref.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
  final members = await (await c.api()).list('/ports/members/', {'port': '${port['id']}'});
  for (final m in members) {
    if ('${(m['user'] as Map?)?['username']}'.toLowerCase() == name || '${m['id']}' == name) return m;
  }
  throw CliError('@$name has no membership, request or invite in ${oneLine(port['name'])}. See: portfly members ${port['uid']}');
}

int _memberSaved(Context c, Object? saved, String text) {
  if (c.term.json) {
    c.term.printJson(saved);
  } else {
    c.term.line(text);
  }
  return 0;
}

Future<int> inviteMember(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final username = c.args.require(1, 'username').replaceFirst(RegExp(r'^@'), '');
  final role = c.args.option('role');
  final saved = await (await c.api()).post('/ports/members/', {
    'port': port['id'],
    'username': username,
    'title': ?role,
  });
  return _memberSaved(c, saved, 'Invited @$username to ${oneLine(port['name'])}. They answer with: portfly invites accept');
}

Future<int> answerRequest(Context c, {required bool accept}) async {
  final port = await c.port(c.args.require(0, 'port'));
  final member = await _member(c, port, c.args.require(1, 'username'));
  final who = '@${(member['user'] as Map?)?['username']}';
  if (member['status'] != 'request' && member['status'] != 'candidate') {
    throw CliError('$who has no pending join request in ${oneLine(port['name'])}. Members are managed on the website.');
  }
  final saved = await (await c.api()).patch('/ports/members/${member['id']}/', {'status': accept ? 'accepted' : 'rejected'});
  return _memberSaved(c, saved, accept ? '$who joined ${oneLine(port['name'])}.' : 'Declined the request of $who.');
}

Future<int> editMember(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final member = await _member(c, port, c.args.require(1, 'username'));
  if (c.args.flag('admin') && c.args.flag('no-admin')) throw const CliError.usage('Use either --admin or --no-admin.');
  final role = c.args.option('role');
  final body = {
    'title': ?role,
    if (c.args.flag('admin')) 'is_admin': true,
    if (c.args.flag('no-admin')) 'is_admin': false,
  };
  if (body.isEmpty) throw const CliError.usage('Nothing to change. Use --role, --admin or --no-admin.');
  final saved = await (await c.api()).patch('/ports/members/${member['id']}/', body);
  return _memberSaved(c, saved, 'Updated @${(member['user'] as Map?)?['username']} in ${oneLine(port['name'])}.');
}

Future<List<Json>> _mine(Context c) async {
  final api = await c.api();
  final all = await api.list('/ports/members/');
  return [
    for (final m in all)
      if ((m['user'] as Map?)?['id'] == api.me && (m['status'] == 'invited' || m['offer'] != null)) m,
  ];
}

Future<int> listInvites(Context c) async {
  final pending = await _mine(c);
  if (c.term.json) {
    c.term.printJson(pending);
    return 0;
  }
  if (pending.isEmpty) {
    c.term.line('No invites or offers.');
    return 0;
  }
  final t = c.term;
  t.table([
    for (final m in pending)
      [
        '${m['port_uid']}',
        oneLine(m['port_name']),
        m['status'] == 'invited'
            ? 'invite${'${m['title'] ?? ''}'.isEmpty ? '' : ' · ${oneLine(m['title'])}'}'
            : 'offer · \$${(m['offer'] as Map?)?['amount']}',
        ago(m['created_at']),
      ],
  ], header: ['UID', 'PORT', 'WHAT', 'SINCE'], flex: 1, styles: [t.dim, null, t.bold, t.dim]);
  t.line();
  t.line(t.dim('Answer with: portfly invites accept <port>  or  portfly invites decline <port>'));
  return 0;
}

Future<int> answerInvite(Context c, {required bool accept}) async {
  final ref = c.args.require(0, 'port');
  final pending = await _mine(c);
  final lower = ref.toLowerCase();
  final found = pending
      .where((m) => m['port_uid'] == ref || '${m['port']}' == ref || '${m['port_name']}'.toLowerCase().contains(lower))
      .toList();
  if (found.isEmpty) throw CliError('No invite or offer from "$ref". See: portfly invites');
  if (found.length > 1) throw CliError('Several invites match "$ref". Use the port uid from: portfly invites');
  final m = found.first;
  final api = await c.api();
  final invite = m['status'] == 'invited';
  final endpoint = invite
      ? '/ports/members/${m['id']}/${accept ? 'accept' : 'decline'}/'
      : '/ports/hiring/${m['id']}/offer/${accept ? 'accept' : 'decline'}/';
  final saved = await api.post(endpoint);
  final port = oneLine(m['port_name']);
  return _memberSaved(
    c,
    saved ?? {'declined': m['id']},
    accept ? 'You joined $port.' : 'Declined the ${invite ? 'invite' : 'offer'} from $port.',
  );
}

Future<int> joinPort(Context c) async {
  final port = await c.port(c.args.require(0, 'port uid'));
  final role = c.args.option('role');
  final note = c.args.option('note');
  final saved = await (await c.api()).post('/ports/${port['uid']}/join/', {
    'role': ?role,
    if (note != null) 'note': await c.text(note, 'note'),
  });
  return _memberSaved(c, saved, 'Request sent to ${oneLine(port['name'])}. The owner will answer.');
}
