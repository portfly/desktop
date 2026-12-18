import 'dart:convert';

import '../api.dart';
import '../args.dart';
import '../context.dart';
import '../term.dart';

Future<int> readChat(Context c) async {
  final port = await c.port(c.args.require(0, 'port'));
  final api = await c.api();
  final follow = c.args.flag('follow');
  Future<List<Json>> latest(int count) async =>
      (await api.list('/ports/messages/', {'port': '${port['id']}', 'ordering': '-created_at'}, count)).reversed.toList();
  final messages = await latest(c.args.number('limit') ?? 20);
  if (c.term.json && !follow) {
    c.term.printJson(messages);
    return 0;
  }
  if (messages.isEmpty && !follow) {
    c.term.line('No messages in ${oneLine(port['name'])} yet.');
    return 0;
  }
  for (final m in messages) {
    _show(c, m);
  }
  if (!follow) return 0;
  if (!c.term.json) c.term.line(c.term.dim('\nWaiting for new messages in ${oneLine(port['name'])}… Ctrl+C to stop.'));
  var last = messages.fold<num>(0, (top, m) => (m['id'] as num? ?? 0) > top ? m['id'] as num : top);
  while (keepFollowing()) {
    await Future<void>.delayed(followEvery);
    final List<Json> fresh;
    try {
      fresh = await latest(50);
    } on CliError catch (e) {
      if (e.code == 77) rethrow;
      continue;
    }
    for (final m in fresh.where((m) => (m['id'] as num? ?? 0) > last)) {
      _show(c, m);
      last = m['id'] as num;
    }
  }
  return 0;
}

Duration followEvery = const Duration(seconds: 3);
bool Function() keepFollowing = () => true;

void _show(Context c, Json m) {
  final t = c.term;
  if (t.json) {
    t.line(jsonEncode(m));
    return;
  }
  final user = m['user'] is Map ? m['user'] as Map : const {};
  if (m['kind'] == 'event') {
    t.line(t.dim('· ${oneLine(m['content'])} · ${ago(m['created_at'])}'));
    return;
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
    return;
  }
  final content = '${m['content'] ?? ''}'.trim();
  if (content.isNotEmpty) {
    for (final line in content.split('\n')) {
      t.line('  $line');
    }
  }
  if (m['image_url'] != null) t.line(t.dim('  [image] ${m['image_url']}'));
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
