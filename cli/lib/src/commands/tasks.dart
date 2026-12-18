import '../api.dart';
import '../args.dart';
import '../context.dart';
import '../term.dart';

Future<int> listTasks(Context c) async {
  final api = await c.api();
  final port = await c.portOption();
  final groupOption = c.args.option('group');
  final group = groupOption == null ? null : c.group(groupOption);
  final backlog = c.args.flag('backlog');
  final done = c.args.flag('done') || group == 'done';
  final priority = c.choice('priority', priorities);
  final search = c.args.option('search');
  final userOption = c.args.option('user');
  final query = {
    if (userOption != null)
      'assignee': '${await c.user(userOption, port)}'
    else if (!c.args.flag('all'))
      'assignee': '${api.me}',
    'port': ?port?['id']?.toString(),
    'group': ?group,
    'priority': ?priority,
    'search': ?search,
    'status': backlog ? 'backlog' : 'task',
    if (!backlog && !done) 'active': 'true',
    if (done) 'ordering': '-done_at',
  };
  final (tasks, ports) = await both(api.list('/ports/tasks/', query, c.args.number('limit')), c.portsById());
  if (c.term.json) {
    c.term.printJson(tasks);
    return 0;
  }
  if (tasks.isEmpty) {
    c.term.line(backlog ? 'The backlog is empty.' : done ? 'No done tasks.' : 'No current tasks.');
    return 0;
  }
  final sections = backlog ? {'backlog': 'Backlog'} : taskGroups;
  final keyWidth = tasks.fold(0, (w, t) => '${t['key']}'.length > w ? '${t['key']}'.length : w);
  var first = true;
  for (final MapEntry(key: id, value: title) in sections.entries) {
    final items = backlog ? tasks : tasks.where((t) => t['group'] == id).toList();
    if (items.isEmpty) continue;
    if (!first) c.term.line();
    first = false;
    c.term.line(c.term.bold('$title (${items.length})'));
    for (final task in items) {
      c.term.line(_row(c, task, keyWidth, port == null ? ports[task['port']] : null, showAssignees: c.args.flag('all')));
    }
  }
  return 0;
}

String _row(Context c, Json task, int keyWidth, Json? port, {bool showAssignees = false}) {
  final t = c.term;
  final key = '${task['key']}'.padRight(keyWidth);
  final mark = switch (task['priority']) {
    'high' => t.red('↑'),
    'low' => t.dim('↓'),
    _ => ' ',
  };
  final extras = <String>[
    if (port != null) oneLine(port['name']),
    if (showAssignees) _assignees(task),
    if ((task['time_spent'] as num? ?? 0) > 0) duration(task['time_spent'] as num?),
  ].where((s) => s.isNotEmpty).toList();
  final running = task['timer_started_at'] != null;
  final suffix = extras.isEmpty ? '' : ' · ${extras.join(' · ')}';
  final runningText = running ? ' ▶' : '';
  var title = oneLine(task['title']);
  final width = t.width;
  final room = width - keyWidth - 6 - suffix.length - runningText.length;
  if (width > 0) {
    if (room >= 16) {
      title = clip(title, room);
    } else {
      title = clip(title, (width - keyWidth - 6).clamp(16, 400));
      return '  $key $mark $title';
    }
  }
  return '  $key $mark $title${t.dim(suffix)}${t.green(runningText)}';
}

String _assignees(Json task) =>
    ((task['assignees'] as List?) ?? const []).whereType<Map>().map((u) => '@${u['username']}').join(', ');

Future<int> showTask(Context c) async {
  final task = await c.task(c.args.require(0, 'task key, e.g. portfly task UXC'));
  if (c.term.json) {
    c.term.printJson(task);
    return 0;
  }
  final t = c.term;
  final port = (await c.portsById())[task['port']];
  final status = task['status'] == 'backlog' ? 'Backlog' : (taskGroups[task['group']] ?? '${task['group']}');
  final started = parseTime(task['timer_started_at']);
  final done = parseTime(task['done_at']);
  t.line('${t.bold('#${task['key']}')}  ${t.bold(oneLine(task['title']))}');
  t.line();
  t.fields([
    ('Port', port == null ? '${task['port_uid']}' : '${oneLine(port['name'])} ${t.dim('(${port['uid']})')}'),
    ('Column', status),
    ('Priority', '${task['priority'] ?? ''}'),
    ('Level', '${task['level'] ?? ''}'),
    ('Type', '${task['type'] ?? ''}'),
    ('Assignees', _assignees(task).isEmpty ? t.dim('nobody') : _assignees(task)),
    ('Time', '${duration(task['time_spent'] as num?)}${started == null ? '' : t.green('  ▶ running since ${clock(started)}')}'),
    ('Done', done == null ? '' : date(done)),
    ('Created', ago(task['created_at'])),
    ('Updated', ago(task['updated_at'])),
    ('Link', c.taskLink(task)),
  ]);
  final desc = '${task['desc'] ?? ''}'.trim();
  if (desc.isNotEmpty) {
    t.line();
    t.line(desc);
  }
  return 0;
}

Future<int> addTask(Context c) async {
  final title = c.args.rest(0);
  if (title.isEmpty) throw const CliError.usage('Missing task title.');
  final portRef = c.args.option('port');
  if (portRef == null) throw const CliError.usage('Missing --port <port>. See: portfly ports');
  final port = await c.port(portRef);
  final group = c.args.option('group');
  final assign = c.args.option('assign');
  final body = {
    'port': port['id'],
    'title': title,
    'status': c.args.flag('backlog') ? 'backlog' : 'task',
    if (c.args.option('desc') != null) 'desc': await c.text(c.args.option('desc'), 'description'),
    'priority': ?c.choice('priority', priorities),
    'level': ?c.choice('level', levels),
    'type': ?c.choice('type', taskTypes),
    if (group != null) 'group': c.group(group),
    if (assign != null) 'assignee_ids': await c.users(assign, port),
  };
  final task = Json.from(await (await c.api()).post('/ports/tasks/', body) as Map);
  if (c.term.json) {
    c.term.printJson(task);
    return 0;
  }
  c.term.line('Created ${c.term.bold('#${task['key']}')}  ${oneLine(task['title'])}');
  c.term.line(c.term.dim(c.taskLink(task)));
  return 0;
}

Future<int> editTask(Context c) async {
  final task = await c.task(c.args.require(0, 'task key'));
  final api = await c.api();
  final group = c.args.option('group');
  final assign = c.args.option('assign');
  final title = c.args.option('title');
  if (c.args.flag('backlog') && c.args.flag('board')) throw const CliError.usage('Use either --backlog or --board.');
  final body = {
    if (title != null) 'title': title.trim(),
    if (c.args.option('desc') != null) 'desc': c.args.option('desc') == '' ? '' : await c.text(c.args.option('desc'), 'description'),
    'priority': ?c.choice('priority', priorities),
    'level': ?c.choice('level', levels),
    'type': ?c.choice('type', taskTypes),
    if (group != null) 'group': c.group(group),
    if (c.args.flag('backlog')) 'status': 'backlog',
    if (c.args.flag('board')) 'status': 'task',
    if (assign != null)
      'assignee_ids': await c.users(assign, (await c.portsById())[task['port']] ?? await api.one('/ports/${task['port_uid']}/')),
  };
  if (body.isEmpty) throw const CliError.usage('Nothing to change. See: portfly task edit --help');
  return _saved(c, await api.patch('/ports/tasks/${task['id']}/', body), 'Updated');
}

Future<int> moveTask(Context c) async {
  final task = await c.task(c.args.require(0, 'task key'));
  final group = c.group(c.args.require(1, 'column: todo, progress, review or done'));
  final saved = await (await c.api()).patch('/ports/tasks/${task['id']}/', {'group': group});
  return _saved(c, saved, 'Moved', to: taskGroups[group]);
}

Future<int> finishTask(Context c) async {
  final task = await c.task(c.args.require(0, 'task key'));
  final saved = await (await c.api()).patch('/ports/tasks/${task['id']}/', {'group': 'done'});
  return _saved(c, saved, 'Done:');
}

int _saved(Context c, Object? saved, String verb, {String? to}) {
  final task = saved is Map ? Json.from(saved) : <String, Object?>{};
  if (c.term.json) {
    c.term.printJson(task);
    return 0;
  }
  c.term.line('$verb ${c.term.bold('#${task['key']}')}  ${oneLine(task['title'])}${to == null ? '' : c.term.dim(' → $to')}');
  return 0;
}

Future<int> deleteTask(Context c) async {
  final task = await c.task(c.args.require(0, 'task key'));
  if (!c.confirm('Delete #${task['key']} "${clip(oneLine(task['title']), 60)}"?')) {
    c.term.line('Nothing deleted.');
    return 1;
  }
  await (await c.api()).delete('/ports/tasks/${task['id']}/');
  if (c.term.json) {
    c.term.printJson({'deleted': task['id'], 'key': task['key']});
  } else {
    c.term.line('Deleted #${task['key']}.');
  }
  return 0;
}

Future<List<Json>> _running(Context c) async {
  final api = await c.api();
  return api.list('/ports/timers/', {'running': '1', 'user': '${api.me}'}, 10);
}

Future<int> startTimer(Context c) async {
  final task = await c.task(c.args.require(0, 'task key'));
  final saved = Json.from(await (await c.api()).post('/ports/tasks/${task['id']}/timer/start/') as Map);
  if (c.term.json) {
    c.term.printJson(saved);
    return 0;
  }
  c.term.line('${c.term.green('▶')} Timer started on ${c.term.bold('#${saved['key']}')}  ${oneLine(saved['title'])}');
  return 0;
}

Future<int> pauseTimer(Context c) async {
  final key = c.args.at(0);
  Object? id;
  if (key != null) {
    id = (await c.task(key))['id'];
  } else {
    final running = await _running(c);
    if (running.isEmpty) {
      if (c.term.json) {
        c.term.printJson(null);
      } else {
        c.term.line('No timer is running.');
      }
      return 0;
    }
    id = running.first['task'];
  }
  final saved = Json.from(await (await c.api()).post('/ports/tasks/$id/timer/pause/') as Map);
  if (c.term.json) {
    c.term.printJson(saved);
    return 0;
  }
  c.term.line('Paused ${c.term.bold('#${saved['key']}')}  ${oneLine(saved['title'])}'
      '${c.term.dim(' · ${duration(saved['time_spent'] as num?)} in total')}');
  return 0;
}

Future<int> showTimer(Context c) async {
  final running = await _running(c);
  if (c.term.json) {
    c.term.printJson(running);
    return 0;
  }
  if (running.isEmpty) {
    c.term.line('No timer is running.');
    return 0;
  }
  for (final entry in running) {
    final started = parseTime(entry['started_at']);
    c.term.line('${c.term.green('▶')} ${c.term.bold('#${entry['task_key']}')}  ${oneLine(entry['task_title'])}'
        '${c.term.dim(' · ${oneLine(entry['port_name'])}')}');
    c.term.line('  ${duration(entry['seconds'] as num?)}${started == null ? '' : c.term.dim(' since ${clock(started)}')}');
  }
  return 0;
}
