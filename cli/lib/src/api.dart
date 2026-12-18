import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import 'args.dart';

const version = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://api.portfly.me');
const siteUrl = String.fromEnvironment('APP_URL', defaultValue: 'https://portfly.me');

const _sessionKey = 'flutter.portfly.session';
const _timeout = Duration(seconds: 30);

typedef Json = Map<String, Object?>;

class Session {
  Session(this.access, this.refresh, this.account);

  String? access;
  final String? refresh;
  final Json account;

  int get userId => (account['id'] as num).toInt();

  static Future<Session> load([Map<String, String>? environment]) async {
    final raw = await _sessionText(environment ?? Platform.environment);
    Object? json;
    try {
      json = raw == null || raw.isEmpty ? null : jsonDecode(raw);
    } on FormatException {
      json = null;
    }
    final account = json is Map ? json['account'] : null;
    if (json is! Map || account is! Map || account['id'] is! num || json['refresh'] is! String) {
      throw const CliError('You are not signed in. Open the Portfly app and sign in first.', 77);
    }
    return Session(json['access'] as String?, json['refresh'] as String?, Json.from(account));
  }

  static Future<String?> _sessionText(Map<String, String> env) async {
    if (Platform.isMacOS) {
      final home = env['HOME'] ?? '';
      for (final domain in [
        '$home/Library/Containers/me.portfly.app/Data/Library/Preferences/me.portfly.app',
        '$home/Library/Preferences/me.portfly.app',
      ]) {
        final result = await Process.run('defaults', ['read', domain, _sessionKey]);
        if (result.exitCode == 0) return (result.stdout as String).trim();
      }
      return null;
    }
    final String file;
    if (Platform.isWindows) {
      file = path.join(env['APPDATA'] ?? '', 'Portfly', 'shared_preferences.json');
    } else {
      final data = env['XDG_DATA_HOME'];
      final base = data == null || data.isEmpty ? path.join(env['HOME'] ?? '', '.local', 'share') : data;
      file = path.join(base, 'me.portfly.app', 'shared_preferences.json');
    }
    try {
      final prefs = jsonDecode(await File(file).readAsString());
      return prefs is Map ? prefs[_sessionKey] as String? : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }
}

class Api {
  Api(this.session, {this.baseUrl = apiUrl});

  final Session session;
  final String baseUrl;
  final _client = http.Client();

  int get me => session.userId;

  Future<Object?> get(String endpoint, [Map<String, String> query = const {}]) => _send('GET', endpoint, query: query);

  Future<Object?> post(String endpoint, [Object? body]) => _send('POST', endpoint, body: body);

  Future<Object?> patch(String endpoint, Object? body) => _send('PATCH', endpoint, body: body);

  Future<Object?> delete(String endpoint) => _send('DELETE', endpoint);

  Future<Json> one(String endpoint, [Map<String, String> query = const {}]) async => _map(await get(endpoint, query));

  Future<List<Json>> list(String endpoint, [Map<String, String> query = const {}, int? limit]) async {
    final items = <Json>[];
    final size = limit == null || limit > 100 ? 100 : limit;
    for (var page = 1; page <= 100; page++) {
      final body = await get(endpoint, {...query, 'page': '$page', 'page_size': '$size'});
      if (body is List) return body.whereType<Map>().map(Json.from).toList();
      final json = _map(body);
      items.addAll(((json['results'] as List?) ?? const []).whereType<Map>().map(Json.from));
      if (json['next'] == null || (limit != null && items.length >= limit)) break;
    }
    return limit == null || items.length <= limit ? items : items.sublist(0, limit);
  }

  void close() => _client.close();

  Json _map(Object? body) => body is Map ? Json.from(body) : <String, Object?>{};

  Map<String, String> _headers({bool auth = true, bool body = false}) => {
    'Accept': 'application/json',
    'Accept-Language': 'en',
    'X-Portfly-Client': 'app',
    'User-Agent': 'Portfly-CLI/$version (${Platform.operatingSystem})',
    if (body) 'Content-Type': 'application/json',
    if (auth && session.access != null) 'Authorization': 'Bearer ${session.access}',
  };

  Future<Object?> _send(String method, String endpoint, {Map<String, String> query = const {}, Object? body}) async {
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: query.isEmpty ? null : query);
    var response = await _request(method, uri, body);
    if (response.statusCode == 401 && await _refresh()) response = await _request(method, uri, body);
    if (response.statusCode == 401) {
      throw const CliError('Your sign-in has expired. Open the Portfly app and sign in again.', 77);
    }
    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    Object? json;
    try {
      json = text.isEmpty ? null : jsonDecode(text);
    } on FormatException {
      json = null;
    }
    if (response.statusCode >= 400) throw CliError(errorText(json, response.statusCode));
    return json;
  }

  Future<http.Response> _request(String method, Uri uri, Object? body) async {
    final request = http.Request(method, uri)..headers.addAll(_headers(body: body != null));
    if (body != null) request.body = jsonEncode(body);
    try {
      return await http.Response.fromStream(await _client.send(request).timeout(_timeout));
    } on TimeoutException {
      throw const CliError('Portfly took too long to answer. Try again.');
    } on SocketException {
      throw const CliError("Couldn't reach Portfly. Check your internet connection.");
    } on http.ClientException {
      throw const CliError("Couldn't reach Portfly. Check your internet connection.");
    }
  }

  Future<bool> _refresh() async {
    final refresh = session.refresh;
    if (refresh == null) return false;
    final request = http.Request('POST', Uri.parse('$baseUrl/auth/refresh/'))
      ..headers.addAll(_headers(auth: false, body: true))
      ..body = jsonEncode({'refresh': refresh});
    try {
      final response = await http.Response.fromStream(await _client.send(request).timeout(_timeout));
      if (response.statusCode != 200) return false;
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      session.access = json is Map ? json['access'] as String? : null;
      return session.access != null;
    } on Exception {
      return false;
    }
  }

  static String errorText(Object? json, int status) {
    String flatten(Object? value) => switch (value) {
      String text => text,
      List items => items.map(flatten).where((s) => s.isNotEmpty).join(' '),
      Map fields => fields.entries
          .map((e) => e.key == 'detail' || e.key == 'non_field_errors' ? flatten(e.value) : '${e.key}: ${flatten(e.value)}')
          .join('\n'),
      _ => '',
    };
    final text = flatten(json).trim();
    if (text.isNotEmpty && text.length < 600) return text;
    return switch (status) {
      403 => "You don't have permission to do this.",
      404 => 'Not found.',
      429 => 'Too many requests. Try again in a minute.',
      >= 500 => 'Portfly is having trouble right now. Try again later.',
      _ => 'Request failed (HTTP $status).',
    };
  }
}
