import '../api.dart';
import '../args.dart';
import '../context.dart';
import '../term.dart';

Future<int> showMe(Context c) async {
  final me = await (await c.api()).one('/auth/me/');
  if (c.term.json) {
    c.term.printJson(me);
    return 0;
  }
  final t = c.term;
  final until = parseTime(me['premium_until']);
  final country = me['country'] is Map ? (me['country'] as Map)['name'] : null;
  t.line('${t.bold(oneLine(me['full_name']))}  ${t.dim('@${me['username']}')}');
  t.line();
  t.fields([
    ('Plan', me['is_premium'] == true ? 'Premium${until == null || until.year > 2040 ? '' : ' until ${date(until)}'}' : 'Free'),
    ('Verified', me['is_verified'] == true ? t.green('yes') : 'no'),
    ('Phone', me['phone_verified'] == true ? t.green('verified') : t.yellow('not verified')),
    ('Open to work', me['is_hiring'] == true ? 'yes' : 'no'),
    ('Country', oneLine(country)),
    ('Timezone', '${me['timezone'] ?? ''}'),
    ('Profile', '$siteUrl/@${me['username']}'),
  ]);
  return 0;
}

Future<int> showStatus(Context c) async {
  final api = await c.api();
  final results = await Future.wait<Object?>([
    api.one('/notifications/unread-count/'),
    api.one('/ports/messages/unread/'),
    api.list('/ports/timers/', {'running': '1', 'user': '${api.me}'}, 10),
  ], eagerError: true);
  final notifications = results[0] as Json;
  final chat = results[1] as Json;
  final timers = results[2] as List<Json>;
  if (c.term.json) {
    c.term.printJson({'notifications': notifications['unread'], 'chat': chat, 'timers': timers});
    return 0;
  }
  final t = c.term;
  final unread = (notifications['unread'] as num? ?? 0).toInt();
  final messages = (chat['unread'] as num? ?? 0).toInt();
  final chats = (chat['ports'] as Map? ?? const {}).values.where((v) => (v as num? ?? 0) > 0).length;
  t.fields([
    ('Notifications', unread == 0 ? t.dim('nothing new') : t.bold('$unread unread')),
    ('Chat', messages == 0 ? t.dim('nothing new') : t.bold('$messages unread in $chats ${chats == 1 ? 'port' : 'ports'}')),
    (
      'Timer',
      timers.isEmpty
          ? t.dim('not running')
          : timers
              .map((e) => '${t.green('▶')} #${e['task_key']} ${clip(oneLine(e['task_title']), 40)} · ${duration(e['seconds'] as num?)}')
              .join('\n${' ' * 15}'),
    ),
  ]);
  return 0;
}

Future<int> listNotifications(Context c) async {
  final all = c.args.flag('all');
  final items = await (await c.api()).list('/notifications/', {'unread': all ? 'false' : 'true'}, c.args.number('limit') ?? 20);
  if (c.term.json) {
    c.term.printJson(items);
    return 0;
  }
  if (items.isEmpty) {
    c.term.line(all ? 'No notifications.' : 'No unread notifications.');
    return 0;
  }
  final t = c.term;
  final idWidth = items.fold(0, (w, n) => '${n['id']}'.length > w ? '${n['id']}'.length : w);
  for (final n in items) {
    final mark = n['is_read'] == true ? ' ' : t.cyan('●');
    final body = oneLine(n['body']);
    final head = '$mark ${t.dim('${n['id']}'.padRight(idWidth))}  ';
    final when = ' · ${ago(n['created_at'])}';
    var text = oneLine(n['title']);
    var rest = body.isEmpty ? '' : ' — $body';
    final room = t.width - idWidth - 5 - when.length;
    if (t.width > 0 && room > 20) {
      text = clip(text, room);
      rest = clip(rest, room - text.length);
      if (rest.length < 4) rest = '';
    }
    t.line('$head${n['is_read'] == true ? text : t.bold(text)}${t.dim('$rest$when')}');
  }
  return 0;
}

Future<int> readNotifications(Context c) async {
  final id = c.args.at(0);
  if (id != null && int.tryParse(id) == null) throw const CliError.usage('Notification id must be a number.');
  final api = await c.api();
  final result = id == null ? await api.post('/notifications/read-all/') : await api.post('/notifications/$id/read/');
  if (c.term.json) {
    c.term.printJson(result);
    return 0;
  }
  c.term.line(id == null ? 'All notifications marked as read.' : 'Notification $id marked as read.');
  return 0;
}
