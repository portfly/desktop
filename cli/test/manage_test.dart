import 'dart:convert';
import 'dart:io';

import 'package:portfly_cli/portfly_cli.dart';
import 'package:portfly_cli/src/api.dart';
import 'package:portfly_cli/src/args.dart';
import 'package:portfly_cli/src/commands/chat.dart';
import 'package:portfly_cli/src/commands/manage.dart';
import 'package:portfly_cli/src/context.dart';
import 'package:portfly_cli/src/term.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer server;
  late List<String> calls;
  late Object? Function(HttpRequest request) handler;

  final port = {
    'id': 1,
    'uid': 'aaaaaaaaaaa',
    'name': 'Online shop',
    'status': 'track',
    'role': 'owner',
    'team': [],
  };

  setUp(() async {
    calls = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      calls.add('${request.method} ${request.uri.path}${body.isEmpty ? '' : ' $body'}');
      final result = handler(request);
      if (result is (int, Object?)) {
        request.response.statusCode = result.$1;
        if (result.$2 != null) request.response.write(jsonEncode(result.$2));
      } else {
        request.response.write(jsonEncode(result));
      }
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  Context context(List<String> raw, {Set<String> flags = const {}, Set<String> options = const {}}) => Context(
    Args.parse(raw, flags: flags, options: options),
    Term(json: false, noColor: true),
    api: Api(Session('a', 'r', {'id': 7}), baseUrl: 'http://${server.address.host}:${server.port}'),
  );

  List<String> writes() => calls.where((c) => !c.startsWith('GET')).toList();

  test('port add sends a private port with the given fields', () async {
    handler = (r) => {...port, 'budget': '500.00', 'payment_verified': false};
    final c = context(['Online', 'shop', '--budget', '500', '--deadline', '2027-02-01', '--roles', 'Designer, Dev', '--hiring'],
        flags: {'hiring'}, options: {'budget', 'deadline', 'roles'});
    expect(await addPort(c), 0);
    expect(jsonDecode(writes().single.split(' ').skip(2).join(' ')), {
      'visibility': 'private',
      'name': 'Online shop',
      'budget': '500',
      'deadline': '2027-02-01',
      'is_hiring': true,
      'roles': ['Designer', 'Dev'],
    });
  });

  test('port edit can clear the budget and deadline', () async {
    handler = (r) => r.uri.path == '/ports/' ? {'results': [port], 'next': null} : port;
    final c = context(['shop', '--budget', 'none', '--deadline', 'none', '--status', 'risk'], options: {'budget', 'deadline', 'status'});
    expect(await editPort(c), 0);
    expect(writes().single, 'PATCH /ports/aaaaaaaaaaa/ {"budget":null,"deadline":null,"status":"risk"}');
  });

  test('a done status cannot be set from here', () async {
    final c = context(['shop', '--status', 'done'], options: {'status'});
    handler = (r) => {'results': [port], 'next': null};
    await expectLater(editPort(c), throwsA(isA<CliError>().having((e) => e.code, 'code', 64)));
  });

  test('invite sends the username and role', () async {
    handler = (r) => r.uri.path == '/ports/' ? {'results': [port], 'next': null} : {'id': 9};
    expect(await inviteMember(context(['shop', '@alex', '--role', 'Designer'], options: {'role'})), 0);
    expect(writes().single, 'POST /ports/members/ {"port":1,"username":"alex","title":"Designer"}');
  });

  group('join requests', () {
    Object? members(String status) => {
      'results': [
        {'id': 5, 'status': status, 'user': {'id': 9, 'username': 'alex'}},
      ],
      'next': null,
    };

    test('a pending request is accepted', () async {
      handler = (r) => switch (r.uri.path) {
        '/ports/' => {'results': [port], 'next': null},
        '/ports/members/' => members('request'),
        _ => {'id': 5},
      };
      expect(await answerRequest(context(['shop', 'alex']), accept: true), 0);
      expect(writes().single, 'PATCH /ports/members/5/ {"status":"accepted"}');
    });

    test('a member is never removed by declining', () async {
      handler = (r) => switch (r.uri.path) {
        '/ports/' => {'results': [port], 'next': null},
        _ => members('accepted'),
      };
      await expectLater(answerRequest(context(['shop', 'alex']), accept: false), throwsA(isA<CliError>()));
      expect(writes(), isEmpty);
    });
  });

  group('my invites and offers', () {
    final mine = {
      'results': [
        {'id': 11, 'port': 1, 'port_uid': 'aaaaaaaaaaa', 'port_name': 'Online shop', 'status': 'invited', 'offer': null, 'user': {'id': 7}},
        {'id': 12, 'port': 2, 'port_uid': 'bbbbbbbbbbb', 'port_name': 'Mobile app', 'status': 'candidate', 'offer': {'amount': '300.00'}, 'user': {'id': 7}},
        {'id': 13, 'port': 3, 'port_uid': 'ccccccccccc', 'port_name': 'Other', 'status': 'invited', 'offer': null, 'user': {'id': 99}},
      ],
      'next': null,
    };

    test('an invite is answered on the membership', () async {
      handler = (r) => r.method == 'GET' ? mine : (204, null);
      expect(await answerInvite(context(['shop']), accept: false), 0);
      expect(writes().single, 'POST /ports/members/11/decline/');
    });

    test('a job offer is answered on hiring', () async {
      handler = (r) => r.method == 'GET' ? mine : {'id': 12};
      expect(await answerInvite(context(['bbbbbbbbbbb']), accept: true), 0);
      expect(writes().single, 'POST /ports/hiring/12/offer/accept/');
    });

    test("someone else's invite is not mine", () async {
      handler = (r) => mine;
      await expectLater(answerInvite(context(['Other']), accept: true), throwsA(isA<CliError>()));
    });
  });

  test('chat --follow shows only new messages', () async {
    var polls = 0;
    handler = (r) {
      if (r.uri.path == '/ports/') return {'results': [port], 'next': null};
      polls++;
      return {
        'results': [
          if (polls > 1) {'id': 3, 'kind': 'message', 'content': 'third', 'user': {'username': 'alex'}},
          {'id': 2, 'kind': 'message', 'content': 'second', 'user': {'username': 'alex'}},
          {'id': 1, 'kind': 'message', 'content': 'first', 'user': {'username': 'alex'}},
        ],
        'next': null,
      };
    };
    followEvery = Duration.zero;
    keepFollowing = () => polls < 4;
    addTearDown(() {
      followEvery = const Duration(seconds: 3);
      keepFollowing = () => true;
    });
    final shown = <String>[];
    final c = context(['shop', '--follow'], flags: {'follow'});
    await IOOverrides.runZoned(() => readChat(c), stdout: () => _Capture(shown));
    final text = shown.join();
    expect('third'.allMatches(text).length, 1);
    expect('first'.allMatches(text).length, 1);
    expect(polls, 4);
  });

  group('completion', () {
    test('suggests commands, subcommands, options and values', () {
      expect(complete(['=ta']), ['task', 'tasks']);
      expect(complete(['task', '=']), ['add', 'delete', 'done', 'edit', 'move']);
      expect(complete(['tasks', '=--p']), ['--port', '--priority']);
      expect(complete(['tasks', '--group', '=']), ['done', 'progress', 'review', 'todo']);
      expect(complete(['port', 'edit', 'shop', '--visibility', '=p']), ['private', 'public']);
      expect(complete(['completion', '=']), ['bash', 'fish', 'powershell', 'zsh']);
      expect(complete(['nothing', '=']), isEmpty);
      expect(complete(['=__']), isEmpty);
    });

    test('scripts exist for every shell', () async {
      for (final shell in ['bash', 'zsh', 'fish', 'powershell']) {
        expect(await run(['completion', shell]), 0);
      }
      expect(await run(['completion', 'tcsh']), 64);
    });
  });
}

class _Capture implements Stdout {
  _Capture(this.out);

  final List<String> out;

  @override
  void writeln([Object? object = '']) => out.add('$object\n');

  @override
  void write(Object? object) => out.add('$object');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
