import 'dart:convert';
import 'dart:io';

import 'package:portfly_cli/src/api.dart';
import 'package:portfly_cli/src/args.dart';
import 'package:portfly_cli/src/context.dart';
import 'package:portfly_cli/src/term.dart';
import 'package:test/test.dart';

typedef Handler = Object? Function(HttpRequest request, String body);

void main() {
  late HttpServer server;
  late List<String> calls;
  late Handler handler;

  setUp(() async {
    calls = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      calls.add('${request.method} ${request.uri} ${request.headers.value('authorization') ?? ''}'.trim());
      final result = handler(request, body);
      if (result is (int, Object?)) {
        request.response.statusCode = result.$1;
        request.response.write(jsonEncode(result.$2));
      } else {
        request.response.write(jsonEncode(result));
      }
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  Api api({String? access = 'old'}) =>
      Api(Session(access, 'refresh-token', {'id': 7, 'username': 'me'}), baseUrl: 'http://${server.address.host}:${server.port}');

  test('refreshes the token once on 401 and repeats the request', () async {
    handler = (request, body) {
      if (request.uri.path == '/auth/refresh/') {
        expect(jsonDecode(body), {'refresh': 'refresh-token'});
        return {'access': 'new'};
      }
      return request.headers.value('authorization') == 'Bearer new' ? {'ok': true} : (401, {'detail': 'expired'});
    };
    final client = api();
    expect(await client.one('/auth/me/'), {'ok': true});
    expect(calls, ['GET /auth/me/ Bearer old', 'POST /auth/refresh/', 'GET /auth/me/ Bearer new']);
    client.close();
  });

  test('a refused refresh means signing in again', () async {
    handler = (request, body) => (401, {'detail': 'no'});
    final client = api();
    await expectLater(client.one('/auth/me/'), throwsA(isA<CliError>().having((e) => e.code, 'code', 77)));
    client.close();
  });

  test('list follows pages and stops at the limit', () async {
    handler = (request, body) {
      final page = int.parse(request.uri.queryParameters['page']!);
      final size = int.parse(request.uri.queryParameters['page_size']!).clamp(1, 2);
      return {
        'results': [for (var i = 0; i < size; i++) {'id': page * 10 + i}],
        'next': page < 3 ? 'more' : null,
      };
    };
    final client = api();
    expect((await client.list('/ports/tasks/', {'status': 'task'})).map((t) => t['id']), [10, 11, 20, 21, 30, 31]);
    calls.clear();
    expect((await client.list('/ports/tasks/', {}, 3)).length, 3);
    expect(calls.length, 2);
    client.close();
  });

  test('server errors become plain messages', () async {
    handler = (request, body) => (400, {'title': ['This field is required.'], 'non_field_errors': ['Port is closed.']});
    final client = api();
    await expectLater(client.post('/ports/tasks/', {}),
        throwsA(isA<CliError>().having((e) => e.message, 'message', 'title: This field is required.\nPort is closed.')));
    client.close();
    expect(Api.errorText(null, 404), 'Not found.');
    expect(Api.errorText({'detail': "You can't do this."}, 403), "You can't do this.");
    expect(Api.errorText(null, 502), contains('trouble'));
  });

  group('Context', () {
    final ports = [
      {'id': 1, 'uid': 'aaaaaaaaaaa', 'name': 'Online shop', 'status': 'track', 'team': [{'user': {'id': 7, 'username': 'me'}}, {'user': {'id': 9, 'username': 'alex'}}]},
      {'id': 2, 'uid': 'bbbbbbbbbbb', 'name': 'Shop archive', 'status': 'done', 'team': []},
      {'id': 3, 'uid': 'ccccccccccc', 'name': 'Mobile app', 'status': 'track', 'team': []},
    ];

    setUp(() {
      handler = (request, body) => switch (request.uri.path) {
        '/ports/' => {'results': ports, 'next': null},
        '/ports/tasks/' => {
          'results': [
            if (request.uri.queryParameters['key']?.toUpperCase() == 'UXC') {'id': 5, 'key': 'UXC', 'port': 1},
            if (request.uri.queryParameters['key'] == 'DUP') ...[{'id': 6, 'key': 'DUP', 'port': 1}, {'id': 8, 'key': 'DUP', 'port': 3}],
          ],
          'next': null,
        },
        _ => (404, {'detail': 'Not found.'}),
      };
    });

    Context context([List<String> raw = const []]) =>
        Context(Args.parse(raw, options: {'port'}), Term(json: false, noColor: true), api: api());

    test('finds a port by uid, id, name or part of the name', () async {
      final c = context();
      expect((await c.port('ccccccccccc'))['id'], 3);
      expect((await c.port('3'))['id'], 3);
      expect((await c.port('mobile APP'))['id'], 3);
      expect((await c.port('shop'))['id'], 1);
      await expectLater(c.port('nothing'), throwsA(isA<CliError>().having((e) => e.message, 'message', contains('No port matches'))));
      c.close();
    });

    test('finds a task by key with or without #', () async {
      final c = context();
      expect((await c.task('#uxc'))['id'], 5);
      await expectLater(c.task('DUP'), throwsA(isA<CliError>().having((e) => e.message, 'message', contains('Add --port'))));
      await expectLater(c.task('NOPE'), throwsA(isA<CliError>().having((e) => e.message, 'message', 'No task #NOPE.')));
      await expectLater(c.task('a b'), throwsA(isA<CliError>().having((e) => e.code, 'code', 64)));
      c.close();
    });

    test('resolves assignees from the port team', () async {
      final c = context();
      final shop = await c.port('Online shop');
      expect(await c.users('me, @alex', shop), [7, 9]);
      await expectLater(c.users('bob', shop), throwsA(isA<CliError>().having((e) => e.message, 'message', contains('@me, @alex'))));
      c.close();
    });

    test('accepts column names people type', () {
      final c = context();
      expect(c.group('In-Progress'), 'progress');
      expect(c.group('doing'), 'progress');
      expect(() => c.group('later'), throwsA(isA<CliError>()));
    });
  });

  group('Session', () {
    late Directory home;

    setUp(() => home = Directory.systemTemp.createTempSync('portfly_cli'));
    tearDown(() => home.deleteSync(recursive: true));

    test('reads the app session', () async {
      if (Platform.isMacOS || Platform.isWindows) return;
      final folder = Directory('${home.path}/me.portfly.app')..createSync();
      final session = jsonEncode({'access': 'a', 'refresh': 'r', 'account': {'id': 42}});
      File('${folder.path}/shared_preferences.json').writeAsStringSync(jsonEncode({'flutter.portfly.session': session}));
      final loaded = await Session.load({'XDG_DATA_HOME': home.path});
      expect(loaded.userId, 42);
      expect(loaded.refresh, 'r');
    });

    test('without a session asks to sign in', () async {
      if (Platform.isMacOS || Platform.isWindows) return;
      await expectLater(Session.load({'XDG_DATA_HOME': home.path}), throwsA(isA<CliError>().having((e) => e.code, 'code', 77)));
    });
  });
}
