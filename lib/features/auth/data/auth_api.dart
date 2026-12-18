import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import 'auth_models.dart';

class AuthApi {
  const AuthApi(this._api);

  final ApiClient _api;

  Future<String> startLogin(String login) async => (await _api.post<Json>('/auth/login/', {'login': login}, false)).string('auth');

  Future<Json> password(String auth, String password) => _api.post<Json>('/auth/login/password/', {'auth': auth, 'password': password}, false);

  Future<Json> verify(String auth, String method, String code) => _api.post<Json>('/auth/login/verify/', {'auth': auth, 'method': method, 'code': code}, false);

  Future<void> resend(String auth) => _api.post<Object?>('/auth/login/resend/', {'auth': auth}, false);

  Future<Json> signup({required String username, required String firstName, required String lastName, required String password, required String language}) =>
      _api.post<Json>('/auth/signup/', {
        'username': username,
        'first_name': firstName,
        'last_name': lastName,
        'password': password,
        'password2': password,
        'language': language,
      }, false);

  Future<String> startReset(String login) async => (await _api.post<Json>('/auth/password/reset/', {'login': login}, false)).string('reset');

  Future<void> resendReset(String reset) => _api.post<Object?>('/auth/password/reset/send/', {'reset': reset}, false);

  Future<void> confirmReset({required String reset, required String code, required String password}) =>
      _api.post<Object?>('/auth/password/reset/confirm/', {'reset': reset, 'code': code, 'password': password, 'password2': password}, false);

  Future<Account> me() async => Account(await _api.get<Json>('/auth/me/'));

  Future<void> setLanguage(String code) => _api.patch<Object?>('/auth/me/', {'language': code});

  Future<void> bindDevice(String key) => _api.post<Object?>('/auth/device/', {'key': key});

  Future<void> logout() => _api.post<Object?>('/auth/logout/');
}
