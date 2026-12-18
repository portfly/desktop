import 'dart:io';

import 'package:path/path.dart' as path;

import 'src/api.dart';
import 'src/args.dart';
import 'src/commands/account.dart';
import 'src/commands/chat.dart';
import 'src/commands/manage.dart';
import 'src/commands/ports.dart';
import 'src/commands/tasks.dart';
import 'src/commands/time.dart';
import 'src/commands/upgrade.dart';
import 'src/completion.dart';
import 'src/context.dart';
import 'src/term.dart';

class Command {
  const Command(
    this.name,
    this.section,
    this.usage,
    this.summary,
    this.run, {
    this.aliases = const [],
    this.details = '',
    this.options = const [],
    this.examples = const [],
    this.hidden = false,
  });

  final String name;
  final String section;
  final String usage;
  final String summary;
  final Future<int> Function(Context) run;
  final List<String> aliases;
  final String details;
  final List<Option> options;
  final List<String> examples;
  final bool hidden;

  Set<String> get flags => {for (final o in options) if (o.value == null) o.name};

  Set<String> get valued => {for (final o in options) if (o.value != null) o.name};
}

class Option {
  const Option(this.name, this.help, {this.value, this.short});

  final String name;
  final String help;
  final String? value;
  final String? short;

  String get label => '${short == null ? '    ' : '-$short, '}--$name${value == null ? '' : ' <$value>'}';
}

const _port = Option('port', 'Port name, uid or id', value: 'port', short: 'p');
const _limit = Option('limit', 'Show at most this many', value: 'n', short: 'n');
const _search = Option('search', 'Find by text', value: 'text', short: 's');
const _desc = Option('desc', 'Description; "-" reads it from stdin', value: 'text', short: 'd');
const _priority = Option('priority', 'low, medium or high', value: 'priority');
const _level = Option('level', 'easy, normal or hard', value: 'level');
const _type = Option('type', 'story, task or bug', value: 'type');
const _assign = Option('assign', 'Usernames separated by commas; "me" for yourself', value: 'users');
const _group = Option('group', 'Column: todo, progress, review or done', value: 'column', short: 'g');
const _user = Option('user', 'Username, "me" or user id', value: 'user', short: 'u');
const _task = Option('task', 'Task key', value: 'key', short: 't');
const _budget = Option('budget', 'Fixed price in USD; "none" removes it', value: 'amount');
const _deadline = Option('deadline', 'Date like 2027-01-31; "none" removes it', value: 'date');
const _visibility = Option('visibility', 'private, link or public', value: 'visibility');
const _roles = Option('roles', 'Roles you hire, separated by commas', value: 'roles');
const _range = [
  Option('today', 'Only today'),
  Option('week', 'This week, from Monday'),
  Option('month', 'This month'),
  Option('since', 'From this date, e.g. 2026-12-01', value: 'date'),
  Option('until', 'Up to and including this date', value: 'date'),
];

Future<int> _help(Context c) async {
  final name = c.args.positional.join(' ').trim();
  if (name.isEmpty) {
    c.term.line(_mainHelp(c.term));
    return 0;
  }
  final command = _find(c.args.positional) ?? (throw CliError.usage('Unknown command: $name'));
  c.term.line(_commandHelp(command.$1, c.term));
  return 0;
}

Future<int> _version(Context c) async {
  final newer = await newerVersion();
  if (c.term.json) {
    c.term.printJson({'version': version, 'latest': ?newer});
    return 0;
  }
  c.term.line('Portfly $version');
  if (newer != null) c.term.line(c.term.dim('Portfly $newer is available. Run: portfly upgrade'));
  return 0;
}

Future<int> _open(Context c) => openApp(c.args.positional);

final commands = <Command>[
  Command('me', 'Account', 'me', 'Your account and plan', showMe, aliases: ['whoami', 'account']),
  Command('status', 'Account', 'status', 'Unread notifications and chat, running timer', showStatus,
      details: 'A quick look at what needs you now. With --json it suits status bars and scripts.'),

  Command('ports', 'Ports', 'ports', 'Your ports', listPorts,
      details: 'Open ports where you are the owner or on the team.',
      options: [
        Option('owner', 'Only ports you own'),
        Option('member', 'Only ports you joined'),
        Option('closed', 'Only completed ports'),
        Option('all', 'Open and completed ports', short: 'a'),
        _search,
        _limit,
      ],
      examples: ['portfly ports', 'portfly ports --owner', 'portfly ports --search shop']),
  Command('port', 'Ports', 'port <port>', 'One port: details, progress and team', showPort,
      examples: ['portfly port "Online shop"', 'portfly port qfb5ldf393q']),
  Command('members', 'Ports', 'members <port>', 'Team, join requests and invites', listMembers,
      aliases: ['team'], options: [_limit]),
  Command('docs', 'Ports', 'docs <port>', 'Documents of a port', listDocuments,
      aliases: ['documents'], options: [_search, _limit]),
  Command('port add', 'Ports', 'port add <name> [options]', 'Create a port', addPort,
      aliases: ['port new', 'port create'],
      details: 'The port starts private. A public port needs a verified phone number. The price is paid on the website.',
      options: [_desc, _budget, _deadline, _visibility, _roles, Option('hiring', 'Open to applications')],
      examples: ['portfly port add "Online shop" --budget 500 --deadline 2027-02-01', 'portfly port add "Landing page" --visibility link']),
  Command('port edit', 'Ports', 'port edit <port> [options]', 'Change a port (owner)', editPort,
      aliases: ['port update', 'port set'],
      options: [
        Option('name', 'New name', value: 'text'),
        _desc,
        _budget,
        _deadline,
        _visibility,
        Option('status', 'track, risk or review', value: 'status'),
        _roles,
        Option('hiring', 'Open to applications'),
        Option('not-hiring', 'Closed to applications'),
      ],
      examples: ['portfly port edit shop --status risk', 'portfly port edit shop --deadline none']),
  Command('invite', 'Ports', 'invite <port> <username>', 'Invite someone to your port', inviteMember,
      aliases: ['members invite'],
      options: [Option('role', 'Their role in the team, e.g. Designer', value: 'title')],
      examples: ['portfly invite shop @alex --role Designer']),
  Command('members accept', 'Ports', 'members accept <port> <username>', 'Accept a join request', (c) => answerRequest(c, accept: true)),
  Command('members decline', 'Ports', 'members decline <port> <username>', 'Decline a join request',
      (c) => answerRequest(c, accept: false)),
  Command('members edit', 'Ports', 'members edit <port> <username>', 'Change a member\'s role or admin rights', editMember,
      options: [
        Option('role', 'Role in the team', value: 'title'),
        Option('admin', 'Can manage tasks'),
        Option('no-admin', 'Not an admin'),
      ],
      examples: ['portfly members edit shop @alex --admin']),
  Command('invites', 'Ports', 'invites', 'Invites and job offers waiting for your answer', listInvites, aliases: ['offers']),
  Command('invites accept', 'Ports', 'invites accept <port>', 'Accept an invite or job offer', (c) => answerInvite(c, accept: true),
      aliases: ['offers accept'], details: 'Accepting a job offer joins the team at the offered amount. Nothing is paid now.'),
  Command('invites decline', 'Ports', 'invites decline <port>', 'Decline an invite or job offer',
      (c) => answerInvite(c, accept: false), aliases: ['offers decline']),
  Command('join', 'Ports', 'join <port uid>', 'Ask to join an open port', joinPort,
      options: [
        Option('role', 'One of the roles the port hires', value: 'role'),
        Option('note', 'A short note to the owner; "-" reads it from stdin', value: 'text'),
      ]),

  Command('tasks', 'Tasks', 'tasks', 'Your current tasks', listTasks,
      details: 'Tasks assigned to you on the boards of open ports, grouped by column. Owners and admins can '
          'see the whole team with --all.',
      options: [
        _port,
        _group,
        _priority,
        _user,
        Option('all', 'Everyone\'s tasks in ports you manage', short: 'a'),
        Option('done', 'Done tasks'),
        Option('backlog', 'Backlog (owner and admin)'),
        _search,
        _limit,
      ],
      examples: ['portfly tasks', 'portfly tasks -p "Online shop" --all', 'portfly tasks --done -n 10']),
  Command('task', 'Tasks', 'task <key>', 'One task', showTask,
      aliases: ['task show'], options: [_port], examples: ['portfly task UXC', 'portfly task "#UXC" --json']),
  Command('task add', 'Tasks', 'task add <title> -p <port>', 'Create a task', addTask,
      aliases: ['task new', 'task create'],
      details: 'Owner or admin. The task goes to the board and its assignees are notified; with --backlog it '
          'stays a plan only owners and admins see.',
      options: [_port, _desc, _assign, _priority, _level, _type, _group, Option('backlog', 'Put it in the backlog')],
      examples: [
        'portfly task add "Fix the login page" -p "Online shop" --assign me --priority high',
        'git log -1 --format=%B | portfly task add "Release notes" -p shop --desc -',
      ]),
  Command('task edit', 'Tasks', 'task edit <key> [options]', 'Change a task', editTask,
      aliases: ['task update', 'task set'],
      options: [
        Option('title', 'New title', value: 'text'),
        _desc,
        _assign,
        _priority,
        _level,
        _type,
        _group,
        Option('backlog', 'Move it to the backlog'),
        Option('board', 'Move it from the backlog to the board'),
        _port,
      ],
      examples: ['portfly task edit UXC --priority low', 'portfly task edit UXC --assign alex,me']),
  Command('task move', 'Tasks', 'task move <key> <column>', 'Move a task: todo, progress, review, done', moveTask,
      options: [_port], examples: ['portfly task move UXC review']),
  Command('task done', 'Tasks', 'task done <key>', 'Mark a task done', finishTask,
      aliases: ['done'], options: [_port]),
  Command('task delete', 'Tasks', 'task delete <key>', 'Delete a task', deleteTask,
      aliases: ['task rm', 'task remove'],
      details: 'Owner or admin. Asks before deleting; --yes skips the question.',
      options: [Option('yes', 'Don\'t ask', short: 'y'), _port]),

  Command('start', 'Time', 'start <key>', 'Start the timer on a task', startTimer,
      aliases: ['timer start'],
      details: 'A timer running on another task pauses. A task in To do moves to In progress.',
      options: [_port]),
  Command('pause', 'Time', 'pause [key]', 'Pause the running timer', pauseTimer,
      aliases: ['stop', 'timer pause', 'timer stop'], options: [_port]),
  Command('timer', 'Time', 'timer', 'The running timer', showTimer, aliases: ['timer status']),
  Command('time', 'Time', 'time', 'Time totals by person and task', timeSummary,
      aliases: ['report'],
      details: 'Owners and admins see the whole team, members see their own time. All time unless a range is given.',
      options: [_port, _user, _task, ..._range, _limit],
      examples: ['portfly time --week', 'portfly time -p "Online shop" --since 2026-12-01 --until 2026-12-15']),
  Command('log', 'Time', 'log', 'Time entries, newest first', timeLog,
      aliases: ['timers'], options: [_port, _user, _task, ..._range, _limit],
      examples: ['portfly log --today --user me', 'portfly log --task UXC']),

  Command('chat', 'Chat', 'chat <port>', 'Latest messages of a port chat', readChat,
      aliases: ['chat show', 'messages'],
      details: 'With --follow new messages keep coming until Ctrl+C; with --json too, one JSON object per line.',
      options: [Option('follow', 'Keep showing new messages', short: 'f'), _limit],
      examples: ['portfly chat "Online shop" -n 50', 'portfly chat shop -f', 'portfly chat shop -f --json | my-bot']),
  Command('send', 'Chat', 'send <port> <text>', 'Send a message; @user and #KEY work', sendMessage,
      aliases: ['chat send'],
      details: 'Without text, or with "-", the message is read from stdin.',
      options: [Option('reply', 'Reply to this message id', value: 'id')],
      examples: ['portfly send shop "Deployed #UXC to staging"', 'echo "Build passed" | portfly send shop']),
  Command('chat read', 'Chat', 'chat read <port>', 'Mark a port chat as read', markChatRead),
  Command('unread', 'Chat', 'unread', 'Unread messages per port', unreadChats, aliases: ['chat unread']),

  Command('notifications', 'Notifications', 'notifications', 'Unread notifications', listNotifications,
      aliases: ['notifs', 'inbox'],
      options: [Option('all', 'Read ones too', short: 'a'), _limit]),
  Command('notifications read', 'Notifications', 'notifications read [id]', 'Mark one or all as read',
      readNotifications, aliases: ['notifs read', 'inbox read']),

  Command('open', 'App', 'open', 'Open the Portfly app (also with no command)', _open),
  Command('upgrade', 'App', 'upgrade', 'Install the latest version of Portfly', upgrade,
      aliases: ['update'],
      details: 'Downloads the new version and installs it like the Upgrade button in the app. On Linux it asks for '
          'your password; on Windows the installer runs in the background; on macOS the new version opens in Finder.',
      options: [Option('check', "Only check, don't install")],
      examples: ['portfly upgrade', 'portfly upgrade --check']),
  Command('completion', 'App', 'completion <shell>', 'Tab completion for bash, zsh, fish or PowerShell', _completion,
      details: 'Prints a script that completes commands, options and their values when you press Tab.\n'
          'Linux packages install it for bash, zsh and fish already.',
      examples: [
        'echo \'source <(portfly completion bash)\' >> ~/.bashrc',
        'echo \'source <(portfly completion zsh)\' >> ~/.zshrc',
        'portfly completion fish > ~/.config/fish/completions/portfly.fish',
        'portfly completion powershell >> \$PROFILE',
      ]),
  Command('__complete', 'App', '__complete', '', _complete, hidden: true),
  Command('help', 'App', 'help [command]', 'Help for a command', _help),
  Command('version', 'App', 'version', 'Show the version', _version),
];

const _topics = {
  'me': 'Your account and plan',
  'status': 'What needs you now: notifications, chat, timer',
  'ports': 'Your ports: create, team, invites, documents',
  'tasks': 'Your tasks: list, add, edit, move, done',
  'timer': 'Start and pause the timer, time reports',
  'chat': 'Read and send port chat messages',
  'notifications': 'Your notifications',
  'upgrade': 'Install the latest version of Portfly',
  'completion': 'Tab completion for your shell',
};

const _families = {'ports': 'Ports', 'tasks': 'Tasks', 'timer': 'Time', 'chat': 'Chat', 'notifications': 'Notifications'};

const _shortcuts = {
  '-h': 'help',
  '--help': 'help',
  '-help': 'help',
  '/?': 'help',
  '-v': 'version',
  '--version': 'version',
  '-version': 'version',
  '-t': 'tasks',
  '--tasks': 'tasks',
  '-tasks': 'tasks',
  '--task': 'tasks',
  '-task': 'tasks',
};

(Command, int)? _find(List<String> words) {
  String norm(String w) => w.toLowerCase();
  if (words.isEmpty) return null;
  final first = _shortcuts[words.first] ?? norm(words.first);
  if (words.length > 1) {
    final two = '$first ${norm(words[1])}';
    for (final command in commands) {
      if (command.name == two || command.aliases.contains(two)) return (command, 2);
    }
  }
  for (final command in commands) {
    if (command.name == first || command.aliases.contains(first)) return (command, 1);
  }
  return null;
}

Future<int> _completion(Context c) async {
  final shell = c.args.require(0, 'shell: bash, zsh, fish or powershell').toLowerCase();
  if (!completionShells.contains(shell)) throw CliError.usage('Unknown shell "$shell". Use: ${completionShells.join(', ')}.');
  c.term.line(completionScript(shell));
  return 0;
}

const _choices = {
  'group': ['todo', 'progress', 'review', 'done'],
  'priority': ['low', 'medium', 'high'],
  'level': ['easy', 'normal', 'hard'],
  'type': ['story', 'task', 'bug'],
  'visibility': ['private', 'link', 'public'],
  'status': ['track', 'risk', 'review'],
};

Future<int> _complete(Context c) async => 0;

/// Tab uchun variantlar: oxirgi so'z "=" bilan keladi (bo'sh so'zni ham shell'lar yo'qotmasin).
List<String> complete(List<String> words) {
  final current = words.isEmpty ? '' : words.last.replaceFirst(RegExp(r'^='), '');
  final before = words.isEmpty ? <String>[] : words.sublist(0, words.length - 1);
  List<String> matching(Iterable<String> items) => items.where((i) => i.startsWith(current)).toSet().toList()..sort();
  final visible = commands.where((c) => !c.hidden);
  if (before.isEmpty) return matching(visible.map((c) => c.name.split(' ').first));
  final found = _find(before);
  if (found == null) return const [];
  final (command, used) = found;
  if (used == 1 && before.length == 1) {
    final subs = visible.where((c) => c.name.startsWith('${command.name.split(' ').first} ') && c.name.contains(' '));
    if (!current.startsWith('-') && subs.isNotEmpty) {
      final words = matching(subs.map((c) => c.name.split(' ')[1]));
      if (words.isNotEmpty || current.isNotEmpty) return words;
    }
  }
  final previous = before.last;
  if (previous.startsWith('--')) {
    final values = _choices[previous.substring(2)];
    if (values != null && command.valued.contains(previous.substring(2))) return matching(values);
  }
  if (command.name == 'completion' && before.length == used) return matching(completionShells);
  if (command.name == 'task move' && before.length == used + 1) return matching(_choices['group']!);
  if (current.startsWith('-')) {
    return matching([for (final o in command.options) '--${o.name}', '--json', '--help']);
  }
  return const [];
}

String _mainHelp(Term t) {
  const width = 16;
  final out = StringBuffer()
    ..writeln('${t.bold('Portfly')} — work together with specialists, from the terminal.')
    ..writeln()
    ..writeln('Usage: portfly <command> [options]')
    ..writeln();
  for (final MapEntry(key: name, value: summary) in _topics.entries) {
    out.writeln('  ${name.padRight(width)}$summary');
  }
  out
    ..writeln()
    ..writeln('  ${'--json'.padRight(width)}JSON output for scripts')
    ..writeln('  ${'-h, --help'.padRight(width)}More about a command, e.g. portfly tasks -h')
    ..writeln()
    ..write('Without a command the Portfly app opens. Sign in there once; the commands use the same account.');
  return out.toString();
}

String _commandHelp(Command c, Term t) {
  final out = StringBuffer()
    ..writeln('Usage: portfly ${c.usage}${c.options.isEmpty || c.usage.contains('[options]') ? '' : ' [options]'}')
    ..writeln()
    ..writeln(c.summary + (c.summary.endsWith('.') ? '' : '.'));
  if (c.details.isNotEmpty) out.writeln(c.details);
  final options = [
    ...c.options,
    const Option('json', 'Print JSON'),
    const Option('help', 'Show this help', short: 'h'),
  ];
  final width = options.fold(0, (w, o) => o.label.length > w ? o.label.length : w) + 2;
  out
    ..writeln()
    ..writeln(t.bold('Options'));
  for (final o in options) {
    out.writeln('  ${o.label.padRight(width)}${o.help}');
  }
  if (c.aliases.isNotEmpty) {
    out
      ..writeln()
      ..writeln('${t.bold('Also')}: ${c.aliases.map((a) => 'portfly $a').join(', ')}');
  }
  final family = _families[c.name];
  if (family != null) {
    final related = commands.where((o) => o.section == family && o != c && !o.hidden).toList();
    final width = related.fold(0, (w, o) => o.usage.length > w ? o.usage.length : w) + 2;
    out
      ..writeln()
      ..writeln(t.bold('Related commands'));
    for (final o in related) {
      out.writeln('  portfly ${o.usage.padRight(width)}${o.summary}');
    }
  }
  if (c.examples.isNotEmpty) {
    out
      ..writeln()
      ..writeln(t.bold('Examples'));
    for (final e in c.examples) {
      out.writeln('  $e');
    }
  }
  return out.toString().trimRight();
}

String? get _bundle {
  final exe = Platform.resolvedExecutable;
  final at = exe.indexOf('.app/');
  return at < 0 ? null : exe.substring(0, at + 4);
}

Future<int> openApp(List<String> args) async {
  try {
    if (Platform.isMacOS) {
      final bundle = _bundle;
      await Process.start('open', [
        if (bundle != null) bundle else ...['-a', 'Portfly'],
        if (args.isNotEmpty) ...['--args', ...args],
      ], mode: ProcessStartMode.detached);
    } else {
      final folder = path.dirname(path.dirname(Platform.resolvedExecutable));
      final app = path.join(folder, Platform.isWindows ? 'portfly.exe' : 'portfly');
      await Process.start(app, args, mode: ProcessStartMode.detached);
    }
    return 0;
  } on ProcessException catch (e) {
    stderr.writeln("Couldn't open Portfly: ${e.message}");
    return 1;
  }
}

/// Terminal buyrug'i: buyruqsiz yoki ilova argumenti (--hidden, havola) bilan — ilovani ochadi.
Future<int> run(List<String> raw) async {
  if (raw.isEmpty || raw.first == '--hidden' || raw.first.contains('://')) return openApp(raw);
  if (raw.first == '__complete') {
    final items = complete(raw.sublist(1));
    if (items.isNotEmpty) stdout.writeln(items.join('\n'));
    return 0;
  }
  final found = _find(raw);
  final term = Term(json: raw.contains('--json'), noColor: raw.contains('--no-color'));
  if (found == null) {
    final word = raw.first.toLowerCase();
    final near = {
      for (final c in commands)
        if (c.name.split(' ').first.startsWith(word.substring(0, word.length.clamp(0, 3))) && !word.startsWith('-'))
          c.name.split(' ').first,
    };
    stderr.writeln('Unknown command: ${raw.first}');
    stderr.writeln(near.isEmpty ? 'Run "portfly help" to see all commands.' : 'Did you mean: ${near.join(', ')}?');
    return 64;
  }
  final (command, used) = found;
  Context? context;
  try {
    final args = Args.parse(raw.sublist(used), flags: command.flags, options: command.valued);
    if (args.flag('help')) {
      term.line(_commandHelp(command, term));
      return 0;
    }
    context = Context(args, term);
    return await command.run(context);
  } on CliError catch (e) {
    stderr.writeln(e.message);
    if (e.code == 64) stderr.writeln('See: portfly help ${command.name}');
    return e.code;
  } finally {
    context?.close();
  }
}
