import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:portfly_vault/portfly_vault.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'client_agent.dart';

abstract interface class TokenStore {
  String? get accessToken;
  String? get refreshToken;

  /// `X-Portfly-Proof` qiymati (qurilma kaliti bo'lsa).
  String? proof(String token, DateTime now);

  Future<void> saveTokens({required String access, String? refresh});

  Future<void> onSessionExpired();
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl, this.tokens, this.language})
    : _http = client ?? http.Client(),
      _base = (baseUrl ?? AppConfig.apiUrl).replaceFirst(RegExp(r'/$'), '');

  final http.Client _http;
  final String _base;
  TokenStore? tokens;
  final clock = ServerClock();

  String Function()? language;
  void Function(String path)? onWrite;
  Future<bool>? _refreshing;

  Future<T> get<T>(String path, {Map<String, Object?>? query, bool auth = true}) => _send<T>('GET', path, query: query, auth: auth);

  Future<T> post<T>(String path, [Object? body, bool auth = true]) => _send<T>('POST', path, body: body, auth: auth);

  Future<T> patch<T>(String path, Object? body) => _send<T>('PATCH', path, body: body);

  Future<T> put<T>(String path, Object? body) => _send<T>('PUT', path, body: body);

  Future<T> delete<T>(String path, [Object? body]) => _send<T>('DELETE', path, body: body);

  /// Fayl yuklash (multipart). `files` — maydon nomi -> fayl yo'li.
  Future<T> upload<T>(
    String path, {
    String method = 'POST',
    Map<String, String> fields = const {},
    Map<String, String> files = const {},
    bool retry = true,
  }) async {
    final request = http.MultipartRequest(method, _uri(path, null))..headers.addAll({..._headers(), ...authorization()});
    request.fields.addAll(fields);
    try {
      for (final e in files.entries) {
        request.files.add(await http.MultipartFile.fromPath(e.key, e.value));
      }
    } catch (_) {
      throw ApiException(0, 'file', '');
    }
    http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(request).timeout(AppConfig.uploadTimeout));
    } catch (_) {
      throw ApiException.network();
    }
    clock.observe(res.headers['date']);
    if (res.statusCode == 401 && retry && await _refresh()) {
      return upload<T>(path, method: method, fields: fields, files: files, retry: false);
    }
    final result = _result<T>(res);
    onWrite?.call(path);
    return result;
  }

  /// Yopiq fayl baytlari. Access token eskirgan bo'lsa, oddiy so'rov kabi yangilanadi.
  Future<Uint8List> bytes(String path) async {
    final res = await _request('GET', path);
    if (res.statusCode < 200 || res.statusCode >= 300) throw ApiException.fromBody(res.statusCode, _body(res));
    return res.bodyBytes;
  }

  /// Uzoq ochiq turadigan javob (SSE). Access token eskirgan bo'lsa bir marta yangilanadi.
  Future<http.StreamedResponse> stream(String path, {bool retry = true}) async {
    final request = http.Request('GET', _uri(path, null))
      ..headers.addAll({..._headers(), 'Accept': 'text/event-stream', ...authorization()});
    final http.StreamedResponse res;
    try {
      res = await _http.send(request).timeout(AppConfig.requestTimeout);
    } catch (_) {
      throw ApiException.network();
    }
    clock.observe(res.headers['date']);
    if (res.statusCode == 401 && retry && await _refresh()) {
      await res.stream.drain<void>();
      return stream(path, retry: false);
    }
    return res;
  }

  Object? _body(http.Response res) {
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    return text.isEmpty ? null : _decode(text);
  }

  T _result<T>(http.Response res) {
    final data = _body(res);
    if (res.statusCode < 200 || res.statusCode >= 300) throw ApiException.fromBody(res.statusCode, data);
    return data as T;
  }

  Uri _uri(String path, Map<String, Object?>? query) {
    final params = <String, String>{
      for (final e in (query ?? const <String, Object?>{}).entries)
        if (e.value != null && e.value != '') e.key: e.value is List ? (e.value! as List).join(',') : '${e.value}',
    };
    return Uri.parse('$_base$path').replace(queryParameters: params.isEmpty ? null : params);
  }

  /// `Authorization` va qurilma imzosi: yopiq fayl va rasmlarni yuklashda ham shu sarlavhalar kerak.
  Map<String, String> authorization() {
    final access = tokens?.accessToken;
    if (access == null) return const {};
    return {'Authorization': 'Bearer $access', ..._proof(access)};
  }

  Map<String, String> _proof(String token) {
    final value = tokens?.proof(token, clock.now());
    return value == null ? const {} : {proofHeader: value};
  }

  Map<String, String> _headers() => {
    'Accept': 'application/json',
    'X-Portfly-Client': 'app',
    if (clientAgent() case final String agent) 'User-Agent': agent,
    if (language?.call() case final String code) 'Accept-Language': code,
  };

  Future<T> _send<T>(String method, String path, {Map<String, Object?>? query, Object? body, bool auth = true}) async {
    final result = _result<T>(await _request(method, path, query: query, body: body, auth: auth));
    if (method != 'GET') onWrite?.call(path);
    return result;
  }

  Future<http.Response> _request(String method, String path, {Map<String, Object?>? query, Object? body, bool auth = true, bool retry = true}) async {
    final headers = _headers();
    if (body != null) headers['Content-Type'] = 'application/json';
    if (auth) headers.addAll(authorization());

    final request = http.Request(method, _uri(path, query))..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(request).timeout(AppConfig.requestTimeout));
    } catch (_) {
      throw ApiException.network();
    }
    clock.observe(res.headers['date']);

    if (res.statusCode == 401 && auth && retry && await _refresh()) {
      return _request(method, path, query: query, body: body, auth: auth, retry: false);
    }

    return res;
  }

  static Object? _decode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }

  Future<bool> _refresh() => _refreshing ??= _rotate().whenComplete(() => _refreshing = null);

  Future<bool> _rotate() async {
    final store = tokens;
    final refresh = store?.refreshToken;
    if (store == null || refresh == null) return false;
    try {
      final res = await _http
          .post(
            _uri('/auth/refresh/', null),
            headers: {..._headers(), 'Content-Type': 'application/json', ..._proof(refresh)},
            body: jsonEncode({'refresh': refresh}),
          )
          .timeout(AppConfig.requestTimeout);
      clock.observe(res.headers['date']);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final pair = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, Object?>;
        await store.saveTokens(access: pair['access']! as String, refresh: pair['refresh'] as String?);
        return true;
      }
      if (res.statusCode == 400 || res.statusCode == 401) await store.onSessionExpired();
      return false;
    } catch (_) {
      return false;
    }
  }

  void close() => _http.close();
}
