class ApiException implements Exception {
  ApiException(this.status, this.code, this.message, {this.fields = const {}, this.data = const {}});

  /// Django REST Framework javobi: {code, detail, ...} yoki {maydon: [xato]}. Matnlar serverda foydalanuvchi tilida yoziladi.
  factory ApiException.fromBody(int status, Object? body) {
    if (body is! Map) return ApiException(status, _statusCode(status), body is String && body.length < 200 ? body : '');
    final map = body.cast<String, Object?>();
    final fields = <String, String>{
      for (final e in map.entries)
        if (e.key != 'code' && e.key != 'detail')
          if (_text(e.value) case final String text) e.key: text,
    };
    final code = _text(map['code']) ?? (status == 400 && fields.isNotEmpty ? 'validation' : _statusCode(status));
    return ApiException(status, code, _text(map['detail']) ?? fields['non_field_errors'] ?? fields.values.firstOrNull ?? '', fields: fields, data: map);
  }

  factory ApiException.network() => ApiException(0, 'network', '');

  final int status;
  final String code;
  final String message;

  final Map<String, String> fields;

  final Map<String, Object?> data;

  static String? _text(Object? value) => switch (value) {
    final String s when s.isNotEmpty => s,
    final List<Object?> list when list.isNotEmpty => _text(list.first),
    _ => null,
  };

  static String _statusCode(int status) => switch (status) {
    401 => 'unauthorized',
    403 => 'forbidden',
    404 => 'not_found',
    413 => 'too_large',
    429 => 'too_many_requests',
    >= 500 => 'server',
    _ => 'http_$status',
  };

  @override
  String toString() => 'ApiException($status, $code, $message)';
}
