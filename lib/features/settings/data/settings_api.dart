import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import 'settings_models.dart';

class SettingsApi {
  const SettingsApi(this._api);

  final ApiClient _api;

  Future<void> updateProfile(Json body) => _api.patch<Object?>('/auth/me/', body);

  Future<void> changeUsername({required String username, required String password}) =>
      _api.post<Object?>('/auth/me/username/', {'username': username, 'password': password});

  Future<void> uploadPhoto(String path) => _api.upload<Object?>('/auth/me/photo/', files: {'photo': path});

  Future<void> deletePhoto() => _api.delete<Object?>('/auth/me/photo/');

  Future<PlanData> plan(Json accountLimits) async {
    final (usage, config) = await (_api.get<Json>('/auth/me/usage/'), _api.get<Json>('/config/', auth: false)).wait;
    final plans = config.object('plans') ?? const {};
    return PlanData(limits: accountLimits, usage: usage, free: plans.object('free') ?? const {}, premium: plans.object('premium') ?? const {});
  }

  Future<StorageData> storage() async {
    final (storage, config) = await (_api.get<Json>('/ports/storage/'), _api.get<Json>('/config/', auth: false)).wait;
    final premium = config.object('plans')?.object('premium');
    return StorageData.fromJson(storage, premiumLimit: premium?.integerOrNull('storage_bytes'));
  }

  Future<SecurityData> security() async {
    final (sessions, activity) = await (_api.get<List<Object?>>('/auth/sessions/'), _api.get<List<Object?>>('/auth/activity/')).wait;
    return SecurityData(
      sessions: [for (final s in sessions) DeviceSession.fromJson((s! as Map).cast<String, Object?>())],
      activity: [for (final e in activity) SignInEvent.fromJson((e! as Map).cast<String, Object?>())],
    );
  }

  Future<void> changePassword({required String current, required String password, required String repeat}) =>
      _api.post<Object?>('/auth/password/', {'old_password': current, 'password': password, 'password2': repeat});

  Future<TotpSetup> startTotp(String password) async => TotpSetup.fromJson(await _api.post<Json>('/auth/2fa/totp/', {'password': password}));

  Future<List<String>> enableTotp(String code) async {
    final json = await _api.post<Json>('/auth/2fa/totp/enable/', {'code': code});
    return [for (final c in (json['recovery_codes'] as List?) ?? const []) '$c'];
  }

  Future<void> disableTotp({required String password, required String code}) =>
      _api.post<Object?>('/auth/2fa/totp/disable/', {'password': password, 'code': code});

  Future<PhoneCodeSent> requestPhone({required String phone, required String password}) async =>
      PhoneCodeSent.fromJson(await _api.post<Json>('/auth/phone/', {'phone': phone, 'password': password}));

  Future<void> verifyPhone({required String code, String? method, String? methodCode}) =>
      _api.post<Object?>('/auth/phone/verify/', {'code': code, ..._proof(method, methodCode)});

  Future<PhoneUnlinkPending?> unlinkPhone({required String password, String? method, String? methodCode}) async {
    final json = await _api.delete<Json?>('/auth/phone/', {'password': password, ..._proof(method, methodCode)});
    return json == null ? null : PhoneUnlinkPending.fromJson(json);
  }

  Future<void> revokeSession(String id) => _api.delete<Object?>('/auth/sessions/$id/');

  Future<void> revokeOthers() => _api.post<Object?>('/auth/sessions/revoke-others/');

  Future<void> logoutEverywhere() => _api.post<Object?>('/auth/logout/all/');

  Map<String, String> _proof(String? method, String? code) => {
    if (method != null && method.isNotEmpty) 'current_method': method,
    if (method != null && method != 'session' && code != null) 'current_code': code,
  };
}
