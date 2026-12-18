import '../api.dart';
import '../args.dart';
import '../context.dart';
import '../term.dart';

Future<int> readChat(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final api = await c.api();
  final messages = (await api.list('/ports/messages/', {'port': '${port['id']}', 'ordering': '-created_at'},
          c.args.number('limit') ?? 20))
      .reversed
      .toList();
  if (c.term.json) {
    c.term.printJson(messages);
    return 0;
  }
  if (messages.isEmpty) {
    c.term.line('No messages in ${oneLine(port['name'])} yet.');
    return 0;
  }
  final t = c.term;
  for (final m in messages) {
    final user = m['user'] is Map ? m['user'] as Map : const {};
    if (m['kind'] == 'event') {
      t.line(t.dim('· ${oneLine(m['content'])} · ${ago(m['created_at'])}'));
      continue;
    }
    t.line();
    t.line('${t.bold(oneLine(user['full_name']))} ${t.dim('@${user['username'] ?? ''} · ${ago(m['created_at'])}')}');
    final reply = m['reply'];
    if (reply is Map) {
      final who = reply['user'] is Map ? '@${(reply['user'] as Map)['username']}: ' : '';
      t.line(t.dim('  ↪ $who${clip(oneLine(reply['content']), 60)}'));
    } else if (m['reply_deleted'] == true) {
      t.line(t.dim('  ↪ deleted message'));
    }
    if (m['deleted_at'] != null) {
      t.line(t.dim('  Message deleted'));
      continue;
    }
    final content = '${m['content'] ?? ''}'.trim();
    for (final line in content.split('\n')) {
      if (content.isNotEmpty) t.line('  $line');
    }
    if (m['image_url'] != null) t.line(t.dim('  [image] ${m['image_url']}'));
  }
  return 0;
}

Future<int> sendMessage(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final text = await c.text(c.args.positional.length > 1 ? c.args.rest(1) : null, 'message text');
  final reply = c.args.option('reply');
  if (reply != null && int.tryParse(reply) == null) throw const CliError.usage('--reply must be a message id.');
  final sent = Json.from(await (await c.api()).post('/ports/messages/', {
    'port': port['id'],
    'content': text,
    if (reply != null) 'reply_to': int.parse(reply),
  }) as Map);
  if (c.term.json) {
    c.term.printJson(sent);
    return 0;
  }
  c.term.line('Sent to ${oneLine(port['name'])}.');
  return 0;
}

Future<int> markChatRead(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final counts = await (await c.api()).post('/ports/messages/read/', {'port': port['id']});
  if (c.term.json) {
    c.term.printJson(counts);
    return 0;
  }
  c.term.line('${oneLine(port['name'])} chat marked as read.');
  return 0;
}

Future<int> unreadChats(Context c) async {
  final (counts, ports) = await both((await c.api()).one('/ports/messages/unread/'), c.portsById());
  if (c.term.json) {
    c.term.printJson(counts);
    return 0;
  }
  final byPort = (counts['ports'] as Map? ?? const {}).entries.where((e) => (e.value as num? ?? 0) > 0).toList();
  if (byPort.isEmpty) {
    c.term.line('No unread messages.');
    return 0;
  }
  final names = {for (final p in ports.values) '${p['id']}': p};
  c.term.table([
    for (final e in byPort) ['${e.value}', oneLine(names['${e.key}']?['name'] ?? e.key), '${names['${e.key}']?['uid'] ?? ''}'],
  ], header: ['UNREAD', 'PORT', 'UID'], flex: 1, styles: [c.term.bold, null, c.term.dim]);
  return 0;
}
