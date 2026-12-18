import 'dart:convert';

import 'device_key.dart';

/// Omborda saqlanadigan sessiya: tokenlar, akkaunt, qurilma kaliti va u serverda bog'langanmi.
class SessionRecord {
  const SessionRecord({required this.access, required this.refresh, required this.account, this.device, this.bound = false});

  final String? access;
  final String? refresh;
  final Map<String, Object?> account;
  final DeviceKey? device;
  final bool bound;

  static SessionRecord? decode(String? text) {
    if (text == null || text.isEmpty) return null;
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    final account = json['account'];
    if (account is! Map) return null;
    return SessionRecord(
      access: json['access'] as String?,
      refresh: json['refresh'] as String?,
      account: account.cast<String, Object?>(),
      device: DeviceKey.fromSeed(json['device'] as String?),
      bound: json['bound'] == true,
    );
  }

  String encode() => jsonEncode({
    'access': access,
    'refresh': refresh,
    'account': account,
    if (device != null) 'device': device!.seed,
    if (bound) 'bound': true,
  });
}
