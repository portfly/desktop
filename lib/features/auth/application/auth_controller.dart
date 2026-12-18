import 'package:flutter/foundation.dart';
import 'package:portfly_vault/portfly_vault.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../../../core/storage/session_store.dart';
import '../data/auth_api.dart';
import '../data/auth_models.dart';

enum AuthStatus { restoring, signedOut, signedIn }

class AuthController extends ChangeNotifier implements TokenStore {
  AuthController(this.api, this._session);

  final AuthApi api;
  final SessionStore _session;

  Future<void> Function()? onSignedIn;

  AuthStatus _status = AuthStatus.restoring;
  String? _access;
  String? _refresh;
  Account? _account;
  DeviceKey? _device;
  bool _bound = false;

  AuthStatus get status => _status;
  Account? get account => _account;
  bool get isSignedIn => _status == AuthStatus.signedIn;

  @override
  String? get accessToken => _access;

  @override
  String? get refreshToken => _refresh;

  @override
  String? proof(String token, DateTime now) => _device?.proof(token, now);

  void restore() {
    final saved = _session.current;
    final access = saved?.access;
    if (saved != null && access != null && saved.account.isNotEmpty) {
      _access = access;
      _refresh = saved.refresh;
      _account = Account(saved.account);
      _device = saved.device;
      _bound = saved.bound;
      _status = AuthStatus.signedIn;
      _restored();
    } else {
      _status = AuthStatus.signedOut;
    }
    notifyListeners();
  }

  Future<void> _restored() async {
    await _bind();
    if (isSignedIn) await reload();
  }

  /// Sessiyani shu qurilma kalitiga bog'laydi (bir marta). Tarmoq xatosida keyingi ochilishda qayta urinadi.
  /// Sessiya boshqa kalitga bog'langan bo'lsa (token boshqa joyda ishlatilgan) — chiqib ketiladi.
  Future<void> _bind() async {
    if (_bound || _access == null) return;
    final device = _device ??= DeviceKey.generate();
    await _persist();
    try {
      await api.bindDevice(device.publicKey);
      _bound = true;
      await _persist();
    } on ApiException catch (e) {
      if (e.code == 'device_bound' || e.status == 401) await _clear();
    }
  }

  Future<void> reload() async {
    try {
      _account = await api.me();
      await _persist();
      notifyListeners();
    } on ApiException {
      return;
    }
  }

  Future<AuthStep> password(String auth, String password) => _step(api.password(auth, password));

  Future<AuthStep> verify(String auth, String method, String code) => _step(api.verify(auth, method, code));

  Future<void> signup({
    required String username,
    required String firstName,
    required String lastName,
    required String password,
    required String language,
  }) async {
    final json = await api.signup(username: username, firstName: firstName, lastName: lastName, password: password, language: language);
    await _signIn(json);
  }

  Future<AuthStep> _step(Future<Json> call) async {
    final json = await call;
    final step = AuthStep.fromJson(json);
    if (step.done) await _signIn(json);
    return step;
  }

  Future<void> _signIn(Json json) async {
    _access = json.string('access');
    _refresh = json.stringOrNull('refresh');
    _device = DeviceKey.generate();
    _bound = false;
    await _bind();
    _account = await api.me();
    _status = AuthStatus.signedIn;
    await _persist();
    await onSignedIn?.call();
    notifyListeners();
  }

  Future<bool> saveLanguage(String code) async {
    final account = _account;
    if (!isSignedIn || account == null) return false;
    if (account.language == code) return true;
    try {
      await api.setLanguage(code);
      _account = account.withLanguage(code);
      await _persist();
      return true;
    } on ApiException {
      return false;
    }
  }

  @override
  Future<void> saveTokens({required String access, String? refresh}) async {
    _access = access;
    _refresh = refresh ?? _refresh;
    await _persist();
  }

  @override
  Future<void> onSessionExpired() => _clear();

  Future<void> logout() async {
    if (_access != null) {
      try {
        await api.logout();
      } on ApiException {
        await _clear();
        return;
      }
    }
    await _clear();
  }

  Future<void> _clear() async {
    _access = null;
    _refresh = null;
    _account = null;
    _device = null;
    _bound = false;
    _status = AuthStatus.signedOut;
    await _session.save(null);
    notifyListeners();
  }

  Future<void> _persist() async {
    await _session.save(
      SessionRecord(access: _access, refresh: _refresh, account: _account?.json ?? const {}, device: _device, bound: _bound),
    );
  }
}
