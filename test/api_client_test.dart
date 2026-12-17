import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/core/network/api_client.dart';
import 'package:portfly_app/core/network/api_exception.dart';

class Tokens implements TokenStore {
  Tokens({this.accessToken, this.refreshToken});

  @override
  String? accessToken;

  @override
  String? refreshToken;

  int expired = 0;

  @override
  Future<void> saveTokens({required String access, String? refresh}) async {
    accessToken = access;
    refreshToken = refresh ?? refreshToken;
  }

  @override
  Future<void> onSessionExpired() async {
    expired++;
    accessToken = refreshToken = null;
  }
}

http.Response reply(int status, Object body) => http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('sends client, language and bearer headers', () async {
    late http.Request seen;
    final api = ApiClient(
      baseUrl: 'http://x',
      tokens: Tokens(accessToken: 'a'),
      language: () => 'ru',
      client: MockClient((r) async {
        seen = r;
        return reply(200, {});
      }),
    );
    await api.get<Object?>('/auth/me/');
    expect(seen.headers['X-Portfly-Client'], 'app');
    expect(seen.headers['Accept-Language'], 'ru');
    expect(seen.headers['Authorization'], 'Bearer a');
    expect(seen.headers.keys.map((k) => k.toLowerCase()), isNot(contains('x-timezone')));
  });

  test('bytes keeps the query and refreshes an expired token', () async {
    final tokens = Tokens(accessToken: 'old', refreshToken: 'r');
    final seen = <Uri>[];
    final api = ApiClient(
      baseUrl: 'http://x',
      tokens: tokens,
      client: MockClient((r) async {
        if (r.url.path == '/auth/refresh/') return reply(200, {'access': 'new'});
        seen.add(r.url);
        return r.headers['Authorization'] == 'Bearer new' ? http.Response.bytes([1, 2, 3], 200) : reply(401, {'code': 'token_not_valid'});
      }),
    );
    expect(await api.bytes('/ports/documents/5/download/?inline=1'), [1, 2, 3]);
    expect(seen.last.toString(), 'http://x/ports/documents/5/download/?inline=1');
    expect(tokens.accessToken, 'new');
  });

  test('bytes reports an API error', () async {
    final api = ApiClient(baseUrl: 'http://x', client: MockClient((r) async => reply(404, {'detail': 'Not found.'})));
    expect(() => api.bytes('/ports/documents/5/download/'), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'not_found')));
  });

  test('refreshes once and retries with the new token', () async {
    final tokens = Tokens(accessToken: 'old', refreshToken: 'r');
    var refreshes = 0;
    final api = ApiClient(
      baseUrl: 'http://x',
      tokens: tokens,
      client: MockClient((r) async {
        if (r.url.path == '/auth/refresh/') {
          refreshes++;
          return reply(200, {'access': 'new'});
        }
        return r.headers['Authorization'] == 'Bearer new' ? reply(200, {'ok': true}) : reply(401, {'code': 'token_not_valid'});
      }),
    );
    final results = await Future.wait([api.get<Map<String, Object?>>('/a/'), api.get<Map<String, Object?>>('/b/')]);
    expect(results.map((e) => e['ok']), [true, true]);
    expect(refreshes, 1);
    expect(tokens.refreshToken, 'r');
  });

  test('a 401 without a refresh token does not block later refreshes', () async {
    final tokens = Tokens();
    var valid = false;
    final api = ApiClient(
      baseUrl: 'http://x',
      tokens: tokens,
      client: MockClient((r) async {
        if (r.url.path == '/auth/refresh/') return reply(200, {'access': 'fresh'});
        return valid && r.headers['Authorization'] == 'Bearer fresh' ? reply(200, {}) : reply(401, {});
      }),
    );
    await expectLater(api.get<Object?>('/late/'), throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)));
    tokens
      ..accessToken = 'expired'
      ..refreshToken = 'r';
    valid = true;
    await api.get<Object?>('/after-login/');
    expect(tokens.accessToken, 'fresh');
  });

  test('a rejected refresh ends the session', () async {
    final tokens = Tokens(accessToken: 'a', refreshToken: 'r');
    final api = ApiClient(baseUrl: 'http://x', tokens: tokens, client: MockClient((r) async => reply(401, {'code': 'token_not_valid', 'detail': 'x'})));
    await expectLater(api.get<Object?>('/a/'), throwsA(isA<ApiException>()));
    expect(tokens.expired, 1);
  });

  test('a network failure on refresh keeps the session', () async {
    final tokens = Tokens(accessToken: 'a', refreshToken: 'r');
    final api = ApiClient(
      baseUrl: 'http://x',
      tokens: tokens,
      client: MockClient((r) async {
        if (r.url.path == '/auth/refresh/') throw http.ClientException('down');
        return reply(401, {});
      }),
    );
    await expectLater(api.get<Object?>('/a/'), throwsA(isA<ApiException>()));
    expect((tokens.expired, tokens.refreshToken), (0, 'r'));
  });

  group('error bodies', () {
    test('code and detail', () {
      final e = ApiException.fromBody(400, {'code': 'wrong_password', 'detail': 'Xato parol'});
      expect((e.code, e.message), ('wrong_password', 'Xato parol'));
    });

    test('validation fields', () {
      final e = ApiException.fromBody(400, {
        'username': ['Band'],
        'password': ['Qisqa'],
      });
      expect(e.code, 'validation');
      expect(e.fields, {'username': 'Band', 'password': 'Qisqa'});
      expect(e.message, 'Band');
    });

    test('drf wraps a coded dict in lists', () {
      final e = ApiException.fromBody(403, {
        'code': ['phone_required'],
        'detail': ['Telefonni ulang'],
      });
      expect((e.code, e.message), ('phone_required', 'Telefonni ulang'));
    });

    test('non field and empty bodies', () {
      expect(
        ApiException.fromBody(400, {
          'non_field_errors': ['x'],
        }).message,
        'x',
      );
      expect(ApiException.fromBody(500, null).code, 'server');
      expect(ApiException.fromBody(404, '<html>').code, 'not_found');
    });
  });
}
