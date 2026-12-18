import 'dart:convert';
import 'dart:io';

import 'api.dart';
import 'args.dart';
import 'term.dart';

const taskGroups = {'progress': 'In progress', 'review': 'In review', 'todo': 'To do', 'done': 'Done'};
const priorities = {'low', 'medium', 'high'};
const levels = {'easy', 'normal', 'hard'};
const taskTypes = {'story', 'task', 'bug'};

const _groupAliases = {
  'todo': 'todo',
  'to-do': 'todo',
  'progress': 'progress',
  'in-progress': 'progress',
  'doing': 'progress',
  'review': 'review',
  'in-review': 'review',
  'done': 'done',
};

class Context {
  Context(this.args, this.term, {Api? api}) : _api = api;

  final Args args;
  final Term term;
  Api? _api;
  List<Json>? _ports;

  Future<Api> api() async => _api ??= Api(await Session.load());

  void close() => _api?.close();

  Future<List<Json>> teamPorts() async => _ports ??= await (await api()).list('/ports/', {'role': 'team'});

  Future<Map<Object?, Json>> portsById() async => {for (final p in await teamPorts()) p['id']: p};

  Future<Json> port(String ref) async {
    final text = ref.trim();
    final lower = text.toLowerCase();
    final ports = await teamPorts();
    var found = ports.where((p) => p['uid'] == text || '${p['id']}' == text || '${p['name']}'.toLowerCase() == lower).toList();
    if (found.isEmpty) found = ports.where((p) => '${p['name']}'.toLowerCase().contains(lower)).toList();
    if (found.length > 1) {
      final open = found.where((p) => p['status'] != 'done').toList();
      if (open.length == 1) found = open;
    }
    if (found.length == 1) return found.first;
    if (found.isEmpty) {
      if (RegExp(r'^[A-Za-z0-9]{11}$').hasMatch(text)) return (await api()).one('/ports/$text/');
      throw CliError('No port matches "$ref". See: portfly ports');
    }
    final list = found.map((p) => '  ${p['uid']}  ${oneLine(p['name'])}').join('\n');
    throw CliError('Several ports match "$ref":\n$list\nUse the port uid.');
  }

  Future<Json?> portOption() async {
    final ref = args.option('port');
    return ref == null ? null : port(ref);
  }

  Future<Json> task(String ref) async {
    final text = ref.trim().replaceFirst(RegExp(r'^#'), '');
    final client = await api();
    if (RegExp(r'^\d+$').hasMatch(text)) return client.one('/ports/tasks/$text/');
    if (!RegExp(r'^[A-Za-z0-9]{2,10}$').hasMatch(text)) throw CliError.usage('"$ref" is not a task key, e.g. UXC.');
    final port = await portOption();
    final found = await client.list('/ports/tasks/', {'key': text, if (port != null) 'port': '${port['id']}'}, 20);
    if (found.length == 1) return found.first;
    if (found.isEmpty) throw CliError('No task #${text.toUpperCase()}${port == null ? '' : ' in ${oneLine(port['name'])}'}.');
    final ports = await portsById();
    final list = found.map((t) => '  ${t['key']}  ${oneLine(ports[t['port']]?['name'] ?? t['port_uid'])}').join('\n');
    throw CliError('Several ports have task #${text.toUpperCase()}:\n$list\nAdd --port <port>.');
  }

  Future<int> user(String ref, Json? port) async {
    final text = ref.trim().replaceFirst(RegExp(r'^@'), '');
    final client = await api();
    if (text.toLowerCase() == 'me') return client.me;
    if (RegExp(r'^\d+$').hasMatch(text)) return int.parse(text);
    final team = port == null ? [for (final p in await teamPorts()) ...teamOf(p)] : teamOf(port);
    for (final user in team) {
      if ('${user['username']}'.toLowerCase() == text.toLowerCase()) return (user['id'] as num).toInt();
    }
    if (port == null) throw CliError('No teammate @$text.');
    final names = {for (final u in team) '@${u['username']}'}.join(', ');
    throw CliError('@$text is not in ${oneLine(port['name'])}. Team: $names');
  }

  List<Json> teamOf(Json port) => [
    for (final member in (port['team'] as List? ?? const []))
      if (member is Map && member['user'] is Map) Json.from(member['user'] as Map),
  ];

  Future<List<int>> users(String refs, Json port) async => [
    for (final ref in refs.split(RegExp(r'[,\s]+')).where((r) => r.isNotEmpty)) await user(ref, port),
  ];

  String group(String value) {
    final group = _groupAliases[value.toLowerCase()];
    if (group == null) throw CliError.usage('Unknown column "$value". Use: todo, progress, review, done.');
    return group;
  }

  String? choice(String name, Set<String> allowed) {
    final value = args.option(name)?.toLowerCase();
    if (value != null && !allowed.contains(value)) {
      throw CliError.usage('Unknown --$name "$value". Use: ${allowed.join(', ')}.');
    }
    return value;
  }

  Future<String> text(String? given, String what) async {
    if (given != null && given != '-' && given.isNotEmpty) return given;
    if (given == '-' || !stdin.hasTerminal) {
      final input = (await stdin.transform(utf8.decoder).join()).trim();
      if (input.isNotEmpty) return input;
    }
    throw CliError.usage('Missing $what.');
  }

  bool confirm(String question) {
    if (args.flag('yes')) return true;
    if (!stdin.hasTerminal) throw const CliError.usage('Add --yes to confirm without asking.');
    stdout.write('$question [y/N] ');
    final answer = stdin.readLineSync(encoding: utf8)?.trim().toLowerCase() ?? '';
    return answer == 'y' || answer == 'yes';
  }

  String portLink(Object? uid) => '$siteUrl/ports/$uid';

  String taskLink(Json task) => '$siteUrl/ports/${task['port_uid']}/tasks?task=${task['key']}';
}

Future<(A, B)> both<A, B>(Future<A> a, Future<B> b) async {
  final results = await Future.wait<Object?>([a, b], eagerError: true);
  return (results[0] as A, results[1] as B);
}

(String?, String?) window(Args args) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  String utc(DateTime t) => t.toUtc().toIso8601String();
  DateTime parse(String value, String name, {bool end = false}) {
    final day = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value);
    final time = DateTime.tryParse(value);
    if (time == null) throw CliError.usage('--$name must be a date like 2026-12-01.');
    return day && end ? time.add(const Duration(days: 1)) : time;
  }

  if (args.flag('today')) return (utc(today), null);
  if (args.flag('week')) return (utc(today.subtract(Duration(days: today.weekday - 1))), null);
  if (args.flag('month')) return (utc(DateTime(now.year, now.month)), null);
  final since = args.option('since');
  final until = args.option('until');
  return (
    since == null ? null : utc(parse(since, 'since')),
    until == null ? null : utc(parse(until, 'until', end: true)),
  );
}
