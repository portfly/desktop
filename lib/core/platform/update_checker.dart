import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';

const _interval = Duration(hours: 1);
const _retryAfter = Duration(minutes: 15);
const _staleAfter = Duration(minutes: 15);

class AppRelease {
  const AppRelease({required this.version, required this.url, this.kind, this.size});

  final String version;

  /// Shu kompyuterga mos fayl; topilmasa — yuklab olish sahifasi.
  final Uri url;

  /// O'rnatish turi (linuxDeb, linuxAppImage, windowsSetup, windowsPortable, macDmg); fayl topilmasa null.
  final String? kind;

  final int? size;
}

/// Saytdagi oxirgi versiyani soatda bir marta, oynaga qaytilganda esa oxirgi tekshiruv eskirgan bo'lsa darhol tekshiradi.
/// Yangisi chiqqan bo'lsa [value] to'ladi va tepada "Install" tugmasi chiqadi.
class UpdateChecker extends ValueNotifier<AppRelease?> {
  UpdateChecker({http.Client? client}) : _injected = client, super(null);

  final http.Client? _injected;
  final version = ValueNotifier<String>('');
  Timer? _timer;
  String? _dismissed;
  AppLifecycleListener? _lifecycle;
  DateTime? _checkedAt;
  bool _checking = false;

  Future<void> start() async {
    version.value = (await PackageInfo.fromPlatform()).version;
    _lifecycle = AppLifecycleListener(onResume: _refreshIfStale, onShow: _refreshIfStale);
    await _cycle();
  }

  Future<void> _cycle() async {
    if (_checking) return;
    _timer?.cancel();
    _checking = true;
    try {
      final done = await check();
      if (done) _checkedAt = DateTime.now();
      _timer = Timer(done ? _interval : _retryAfter, _cycle);
    } finally {
      _checking = false;
    }
  }

  void _refreshIfStale() {
    final at = _checkedAt;
    if (at != null && DateTime.now().difference(at) < _staleAfter) return;
    unawaited(_cycle());
  }

  @visibleForTesting
  Future<bool> check({String? current, String? fileKey}) async {
    final client = _injected ?? http.Client();
    try {
      final site = Uri.parse(AppConfig.siteUrl);
      final feed = site.resolve('/releases/desktop.json');
      final response = await client.get(feed).timeout(AppConfig.requestTimeout);
      if (response.statusCode != 200) return false;
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      final release = json is Map<String, Object?> ? json['release'] : null;
      if (release is! Map<String, Object?>) return true;
      final latest = release['version'] as String? ?? '';
      if (latest == _dismissed || !isNewerVersion(latest, current ?? version.value)) {
        value = null;
        return true;
      }
      final files = release['files'];
      final file = files is Map<String, Object?> ? files[fileKey ?? _installedKind()] : null;
      final url = file is Map<String, Object?> ? file['url'] as String? : null;
      final size = file is Map<String, Object?> ? file['size'] as int? : null;
      value = AppRelease(version: latest, url: site.resolve(url ?? '/download'), kind: url == null ? null : fileKey ?? _installedKind(), size: size);
      return true;
    } catch (e) {
      debugPrint('UpdateChecker: $e');
      return false;
    } finally {
      if (_injected == null) client.close();
    }
  }

  void dismiss() {
    _dismissed = value?.version;
    value = null;
  }

  String _installedKind() => switch (defaultTargetPlatform) {
    TargetPlatform.windows =>
      File('${File(Platform.resolvedExecutable).parent.path}${Platform.pathSeparator}unins000.exe').existsSync() ? 'windowsSetup' : 'windowsPortable',
    TargetPlatform.macOS => 'macDmg',
    _ => Platform.environment.containsKey('APPIMAGE') ? 'linuxAppImage' : 'linuxDeb',
  };

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
    version.dispose();
    super.dispose();
  }
}

bool isNewerVersion(String latest, String current) {
  final a = _parts(latest);
  final b = _parts(current);
  if (a == null || b == null) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

List<int>? _parts(String version) {
  final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(version);
  return match == null ? null : [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
}
