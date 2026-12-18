import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:url_launcher/url_launcher.dart';

import 'app_updater.dart';
import 'update_checker.dart';

enum UpdateStage { idle, downloading, installing }

typedef ProcessStarter = Future<Process> Function(String executable, List<String> arguments, {ProcessStartMode mode});
typedef UrlOpener = Future<bool> Function(Uri url);

const _relaunchDelay = '1';
const _tempPrefix = 'portfly-update';
const _windowsSilent = ['/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'];

Future<Process> _start(String executable, List<String> arguments, {ProcessStartMode mode = ProcessStartMode.normal}) =>
    Process.start(executable, arguments, mode: mode);

Future<bool> _pkexecInstalled() async => (await Process.run('sh', ['-c', 'command -v pkexec'])).exitCode == 0;

Future<bool> _open(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);

/// Yangi versiyani ilova ichida yuklab oladi va o'rnatadi. O'zini almashtira olmaydigan nusxada (portable, fayl topilmadi) yuklab olish sahifasini ochadi.
class UpdateInstaller extends ChangeNotifier {
  UpdateInstaller({
    http.Client? client,
    ProcessStarter? start,
    UrlOpener? open,
    this.environment,
    this.executable,
    this.tempRoot,
    Future<bool> Function()? hasPkexec,
  }) : _injected = client,
       _startProcess = start ?? _start,
       _openUrl = open ?? _open,
       _hasPkexec = hasPkexec ?? _pkexecInstalled;

  final http.Client? _injected;
  final ProcessStarter _startProcess;
  final UrlOpener _openUrl;
  final Map<String, String>? environment;
  final String? executable;
  final Directory? tempRoot;
  final Future<bool> Function() _hasPkexec;

  UpdateStage stage = UpdateStage.idle;

  /// Yuklanish ulushi (0..1); hajmi noma'lum bo'lsa null.
  double? progress;

  Map<String, String> get _env => environment ?? Platform.environment;
  Directory get _tempRoot => tempRoot ?? Directory.systemTemp;
  String get _executable => executable ?? Platform.resolvedExecutable;

  void _set(UpdateStage next, [double? share]) {
    stage = next;
    progress = share;
    notifyListeners();
  }

  /// true — o'rnatish boshlandi yoki sahifa ochildi; false — bekor qilindi yoki xato.
  Future<bool> install(AppRelease release, {required AsyncCallback quit}) async {
    if (stage != UpdateStage.idle) return false;
    final kind = release.kind;
    if (kind == 'macDmg' && AppUpdater.supported) return AppUpdater.checkNow();
    if (kind != 'linuxDeb' && kind != 'linuxAppImage' && kind != 'windowsSetup') return _openUrl(release.url);
    try {
      return switch (kind) {
        'linuxAppImage' => await _replaceAppImage(release, quit),
        'windowsSetup' => await _runSetup(release, quit),
        _ => await _installDeb(release, quit),
      };
    } catch (e) {
      debugPrint('UpdateInstaller: $e');
      _set(UpdateStage.idle);
      return false;
    }
  }

  /// Oldingi yangilanishdan qolgan yuklangan fayllarni o'chiradi. Hali ishlayotgan o'rnatuvchining fayli keyingi safar o'chadi.
  Future<void> cleanUp() async {
    try {
      await for (final entry in _tempRoot.list()) {
        if (entry is Directory && path.basename(entry.path).startsWith(_tempPrefix)) {
          await entry.delete(recursive: true).then<void>((_) {}, onError: (Object _) {});
        }
      }
    } catch (e) {
      debugPrint('UpdateInstaller: $e');
    }
  }

  Future<File> _download(AppRelease release, File target) async {
    _set(UpdateStage.downloading, release.size == null ? null : 0);
    final client = _injected ?? http.Client();
    try {
      final response = await client.send(http.Request('GET', release.url));
      if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}', uri: release.url);
      final total = release.size ?? response.contentLength;
      final sink = target.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (total != null && total > 0) _set(UpdateStage.downloading, (received / total).clamp(0, 1).toDouble());
        }
      } finally {
        await sink.close();
      }
      if (release.size != null && received != release.size) throw const FileSystemException('Incomplete download');
      _set(UpdateStage.installing);
      return target;
    } catch (_) {
      if (target.existsSync()) await target.delete();
      rethrow;
    } finally {
      if (_injected == null) client.close();
    }
  }

  Future<File> _tempFile(AppRelease release) async {
    final folder = await _tempRoot.createTemp(_tempPrefix);
    return File(path.join(folder.path, path.basename(release.url.path)));
  }

  Future<File> _downloadToTemp(AppRelease release) async {
    final file = await _tempFile(release);
    try {
      return await _download(release, file);
    } catch (_) {
      await _removeFolder(file);
      rethrow;
    }
  }

  Future<void> _removeFolder(File file) async {
    try {
      await file.parent.delete(recursive: true);
    } catch (e) {
      debugPrint('UpdateInstaller: $e');
    }
  }

  Future<bool> _installDeb(AppRelease release, AsyncCallback quit) async {
    final file = await _downloadToTemp(release);
    if (!await _hasPkexec()) {
      _set(UpdateStage.idle);
      return _openUrl(Uri.file(file.path));
    }
    final process = await _startProcess('sh', [
      '-c',
      'pkexec apt-get install -y "\$1" >/dev/null 2>&1 || exit 1; (sleep $_relaunchDelay; exec "\$2" >/dev/null 2>&1) & exit 0',
      'portfly-update',
      file.path,
      _executable,
    ]);
    final code = await process.exitCode;
    await _removeFolder(file);
    if (code == 0) {
      await quit();
      return true;
    }
    _set(UpdateStage.idle);
    return false;
  }

  Future<bool> _replaceAppImage(AppRelease release, AsyncCallback quit) async {
    final target = _env['APPIMAGE'];
    if (target == null || target.isEmpty) return _openUrl(release.url);
    final part = await _download(release, File('$target.part'));
    try {
      final chmod = await Process.run('chmod', ['755', part.path]);
      if (chmod.exitCode != 0) throw FileSystemException('chmod failed', part.path);
      await part.rename(target);
    } catch (_) {
      if (part.existsSync()) await part.delete();
      rethrow;
    }
    await _startProcess('sh', ['-c', 'sleep $_relaunchDelay && exec "\$1"', 'portfly-update', target], mode: ProcessStartMode.detached);
    await quit();
    return true;
  }

  Future<bool> _runSetup(AppRelease release, AsyncCallback quit) async {
    final file = await _downloadToTemp(release);
    await _startProcess(file.path, _windowsSilent, mode: ProcessStartMode.detached);
    await quit();
    return true;
  }
}
