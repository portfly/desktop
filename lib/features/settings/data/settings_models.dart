import '../../../core/network/json.dart';

class DeviceSession {
  const DeviceSession({
    required this.id,
    required this.platform,
    required this.ip,
    required this.country,
    required this.isMobile,
    required this.lastActive,
    required this.current,
    required this.trustedAt,
  });

  factory DeviceSession.fromJson(Json json) => DeviceSession(
    id: json.string('id'),
    platform: json.string('platform'),
    ip: json.string('ip'),
    country: json.string('country'),
    isMobile: json.flag('is_mobile'),
    lastActive: json.date('last_active'),
    current: json.flag('current'),
    trustedAt: json.date('trusted_at'),
  );

  final String id;
  final String platform;
  final String ip;
  final String country;
  final bool isMobile;
  final DateTime? lastActive;
  final bool current;
  final DateTime? trustedAt;

  String get place => [country, ip].where((s) => s.isNotEmpty).join(' · ');
}

enum SignInResult { success, failed, incomplete }

class SignInEvent {
  const SignInEvent({required this.reset, required this.when, required this.platform, required this.ip, required this.country, required this.result});

  factory SignInEvent.fromJson(Json json) => SignInEvent(
    reset: json.string('kind') == 'reset',
    when: json.date('when'),
    platform: json.string('platform'),
    ip: json.string('ip'),
    country: json.string('country'),
    result: switch (json.string('result')) {
      'success' => SignInResult.success,
      'failed' => SignInResult.failed,
      _ => SignInResult.incomplete,
    },
  );

  final bool reset;
  final DateTime? when;
  final String platform;
  final String ip;
  final String country;
  final SignInResult result;

  String get place => [country, ip].where((s) => s.isNotEmpty).join(' · ');
}

class SecurityData {
  const SecurityData({required this.sessions, required this.activity});

  final List<DeviceSession> sessions;
  final List<SignInEvent> activity;

  DateTime? get trustedAt => sessions.where((s) => s.current).firstOrNull?.trustedAt;

  bool get trusted {
    final at = trustedAt;
    return at == null || !at.isAfter(DateTime.now());
  }
}

class TotpSetup {
  const TotpSetup({required this.secret, required this.uri, required this.qr});

  factory TotpSetup.fromJson(Json json) => TotpSetup(secret: json.string('secret'), uri: json.string('uri'), qr: json.string('qr'));

  final String secret;
  final String uri;
  final String qr;

  String? get svg {
    try {
      return Uri.parse(qr).data?.contentAsString();
    } catch (_) {
      return null;
    }
  }
}

class PhoneCodeSent {
  const PhoneCodeSent({required this.maskedPhone, required this.resendIn, required this.botUrl, required this.currentMethods});

  factory PhoneCodeSent.fromJson(Json json) => PhoneCodeSent(
    maskedPhone: json.string('masked_phone'),
    resendIn: json.integer('resend_in'),
    botUrl: json.string('bot_url'),
    currentMethods: [for (final m in (json['current_methods'] as List?) ?? const []) '$m'],
  );

  final String maskedPhone;
  final int resendIn;
  final String botUrl;
  final List<String> currentMethods;
}

class PhoneUnlinkPending {
  const PhoneUnlinkPending({required this.currentMethods, required this.resendIn});

  factory PhoneUnlinkPending.fromJson(Json json) =>
      PhoneUnlinkPending(currentMethods: [for (final m in (json['current_methods'] as List?) ?? const []) '$m'], resendIn: json.integer('resend_in'));

  final List<String> currentMethods;
  final int resendIn;
}

class PlanData {
  const PlanData({required this.limits, required this.usage, required this.free, required this.premium});

  final Json limits;
  final Json usage;
  final Json free;
  final Json premium;
}

class StorageData {
  const StorageData({required this.used, required this.limit, required this.ports, this.premiumLimit});

  factory StorageData.fromJson(Json json, {int? premiumLimit}) => StorageData(
    used: json.integer('used'),
    limit: json.integerOrNull('limit'),
    ports: json.objects('ports').map(PortStorage.new).toList(),
    premiumLimit: premiumLimit,
  );

  final int used;
  final int? limit;
  final List<PortStorage> ports;
  final int? premiumLimit;

  bool get full => limit != null && used >= limit!;
  int get documentsBytes => ports.fold(0, (sum, p) => sum + p.documentsBytes);
  int get imagesBytes => ports.fold(0, (sum, p) => sum + p.imagesBytes);
}

class PortStorage {
  const PortStorage(this.json);

  final Json json;

  String get uid => json.string('uid');
  String get name => json.string('name');
  bool get closed => json.string('status') == 'done';
  int get documents => json.integer('documents');
  int get documentsBytes => json.integer('documents_bytes');
  int get imagesBytes => json.integer('images_bytes');
  int get total => json.integer('total');
}
