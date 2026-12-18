import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../api.dart';
import '../args.dart';
import '../context.dart';

const _tempPrefix = 'portfly-update';
const _linuxApp = '/opt/portfly/portfly';
const _windowsSilent = ['/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'];

class Release {
  const Release(this.version, this.kind, this.url, this.size);

  final String version;
  final String? kind;
  final Uri? url;
  final int? size;
}

typedef Runner = Future<int> Function(String executable, List<String> arguments, {bool detached});

Future<int> _run(String executable, List<String> arguments, {bool detached = false}) async {
  if (detached) {
    await Process.start(executable, arguments, mode: ProcessStartMode.detached);
    return 0;
  }
  final process = await Process.start(executable, arguments, mode: ProcessStartMode.inheritStdio);
  return process.exitCode;
}

/// Yangi versiyani tekshiradi va ilovadagi Upgrade tugmasi kabi o'rnatadi: .deb, AppImage, Windows installer, macOS DMG.
class Upgrader {
  Upgrader({
    http.Client? client,
    Map<String, String>? environment,
    String? executable,
    Directory? tempRoot,
    Runner? run,
    String? os,
    bool Function()? appRunning,
    this.current = version,
  }) : _appRunning = appRunning,
       client = client ?? http.Client(),
       env = environment ?? Platform.environment,
       exe = executable ?? Platform.resolvedExecutable,
       temp = tempRoot ?? Directory.systemTemp,
       runner = run ?? _run,
       os = os ?? Platform.operatingSystem;

  final http.Client client;
  final Map<String, String> env;
  final String exe;
  final Directory temp;
  final Runner runner;
  final String os;
  final String current;
  final bool Function()? _appRunning;

  bool get isRelease => parseVersion(current) != null;

  String? get kind {
    switch (os) {
      case 'windows':
        final app = path.dirname(path.dirname(exe));
        return File(path.join(app, 'unins000.exe')).existsSync() ? 'windowsSetup' : 'windowsPortable';
      case 'macos':
        return exe.contains('.app/') ? 'macDmg' : null;
      case 'linux':
        if ((env['APPIMAGE'] ?? '').isNotEmpty) return 'linuxAppImage';
        return exe.startsWith('/opt/portfly/') ? 'linuxDeb' : null;
    }
    return null;
  }

  Future<Release> latest({Duration timeout = const Duration(seconds: 20)}) async {
    final site = Uri.parse(siteUrl);
    final http.Response response;
    try {
      response = await client.get(site.resolve('/releases/desktop.json')).timeout(timeout);
    } on TimeoutException {
      throw const CliError("Couldn't check for updates: Portfly took too long to answer.");
    } on IOException {
      throw const CliError("Couldn't check for updates. Check your internet connection.");
    } on http.ClientException {
      throw const CliError("Couldn't check for updates. Check your internet connection.");
    }
    if (response.statusCode != 200) throw CliError("Couldn't check for updates (HTTP ${response.statusCode}).");
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    final release = json is Map ? json['release'] : null;
    if (release is! Map || release['version'] is! String) throw const CliError("Couldn't check for updates.");
    final files = release['files'];
    final file = files is Map ? files[kind] : null;
    final url = file is Map ? file['url'] as String? : null;
    return Release(
      release['version'] as String,
      url == null ? null : kind,
      url == null ? null : site.resolve(url),
      file is Map ? (file['size'] as num?)?.toInt() : null,
    );
  }

  bool isNewer(Release release) => isNewerVersion(release.version, current);

  Uri get downloadPage => Uri.parse(siteUrl).resolve('/download');

  Future<File> download(Release release, File target, {void Function(double? share)? progress}) async {
    final response = await client.send(http.Request('GET', release.url!));
    if (response.statusCode != 200) throw CliError('Download failed (HTTP ${response.statusCode}).');
    final total = release.size ?? response.contentLength;
    final sink = target.openWrite();
    var received = 0;
    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        progress?.call(total == null || total <= 0 ? null : (received / total).clamp(0, 1).toDouble());
      }
    } finally {
      await sink.close();
    }
    if (release.size != null && received != release.size) {
      await target.delete();
      throw const CliError('The download was cut off. Try again.');
    }
    return target;
  }

  Future<File> tempFile(Release release) async {
    final folder = await temp.createTemp(_tempPrefix);
    return File(path.join(folder.path, path.basename(release.url!.path)));
  }

  Future<bool> _has(String command) async => await runner('sh', ['-c', 'command -v $command >/dev/null 2>&1']) == 0;

  Future<void> installDeb(File file) async {
    final apt = await _has('apt-get');
    final command = apt ? ['apt-get', 'install', '-y', file.path] : ['dpkg', '-i', file.path];
    final root = env['USER'] == 'root' || await runner('sh', ['-c', '[ "\$(id -u)" = 0 ]']) == 0;
    final elevated = root ? command : (await _has('sudo') ? ['sudo', ...command] : ['pkexec', ...command]);
    final running = (_appRunning ?? linuxAppRunning)();
    final code = await runner(elevated.first, elevated.sublist(1));
    if (code != 0) throw const CliError('Installing failed. Nothing was changed.');
    if (running) await runner(_linuxApp, ['--hidden'], detached: true);
  }

  bool linuxAppRunning() {
    try {
      for (final entry in Directory('/proc').listSync()) {
        if (!RegExp(r'^\d+$').hasMatch(path.basename(entry.path))) continue;
        try {
          if (Link('${entry.path}/exe').targetSync().startsWith(_linuxApp)) return true;
        } on FileSystemException {
          continue;
        }
      }
    } on FileSystemException {
      return false;
    }
    return false;
  }

  Future<void> replaceAppImage(Release release, {void Function(double?)? progress}) async {
    final target = env['APPIMAGE']!;
    final part = File('$target.part');
    try {
      await download(release, part, progress: progress);
      if (await runner('chmod', ['755', part.path]) != 0) throw const CliError("Couldn't make the new AppImage runnable.");
      await part.rename(target);
    } catch (_) {
      if (part.existsSync()) await part.delete();
      rethrow;
    }
  }

  void close() => client.close();
}

Future<int> upgrade(Context c) async {
  final upgrader = Upgrader();
  try {
    return await runUpgrade(c, upgrader);
  } finally {
    upgrader.close();
  }
}

Future<int> runUpgrade(Context c, Upgrader u) async {
  final t = c.term;
  final release = await u.latest();
  final newer = u.isRelease && u.isNewer(release);
  if (c.args.flag('check') || !newer) {
    if (t.json) {
      t.printJson({'current': u.current, 'latest': release.version, 'update_available': newer});
    } else if (!u.isRelease) {
      t.line('This is a development build. The latest Portfly is ${release.version}.');
    } else {
      t.line(newer ? 'Portfly ${release.version} is available (you have ${u.current}). Run: portfly upgrade' : 'Portfly ${u.current} is up to date.');
    }
    return 0;
  }
  if (release.url == null) {
    t.line('Portfly ${release.version} is available. This copy can\'t upgrade itself; download it from ${u.downloadPage}');
    return 0;
  }
  var shown = -1;
  void progress(double? share) {
    if (t.json || !stderr.hasTerminal) return;
    final percent = share == null ? -1 : (share * 100).floor();
    if (percent == shown) return;
    shown = percent;
    stderr.write('\rDownloading Portfly ${release.version}${percent < 0 ? '…' : ' $percent%'}');
  }

  void done() {
    if (shown != -1 || (!t.json && stderr.hasTerminal)) stderr.write('\r\x1B[K');
  }

  String result;
  switch (release.kind) {
    case 'linuxAppImage':
      await u.replaceAppImage(release, progress: progress);
      done();
      result = 'Portfly ${release.version} is ready. Start the AppImage again to use it.';
    case 'linuxDeb':
      final file = await u.tempFile(release);
      try {
        await u.download(release, file, progress: progress);
        done();
        if (!t.json) t.line('Installing Portfly ${release.version}…');
        await u.installDeb(file);
      } finally {
        await file.parent.delete(recursive: true).then<void>((_) {}, onError: (Object _) {});
      }
      result = 'Portfly ${release.version} is installed.';
    case 'windowsSetup':
      final file = await u.tempFile(release);
      await u.download(release, file, progress: progress);
      done();
      await u.runner(file.path, _windowsSilent, detached: true);
      result = 'Installing Portfly ${release.version} in the background. Portfly opens when it is done.';
    case 'macDmg':
      final file = await u.tempFile(release);
      await u.download(release, file, progress: progress);
      done();
      await u.runner('open', [file.path], detached: true);
      result = 'Portfly ${release.version} is open in Finder. Drag Portfly to Applications and replace the old one.';
    default:
      t.line('Portfly ${release.version} is available. Download it from ${u.downloadPage}');
      return 0;
  }
  if (t.json) {
    t.printJson({'current': u.current, 'latest': release.version, 'installed': release.kind != 'macDmg'});
  } else {
    t.line(result);
  }
  return 0;
}

Future<String?> newerVersion({Duration timeout = const Duration(seconds: 3)}) async {
  final upgrader = Upgrader();
  try {
    if (!upgrader.isRelease) return null;
    final release = await upgrader.latest(timeout: timeout);
    return upgrader.isNewer(release) ? release.version : null;
  } on Object {
    return null;
  } finally {
    upgrader.close();
  }
}

List<int>? parseVersion(String value) {
  final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(value);
  return match == null ? null : [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
}

bool isNewerVersion(String latest, String current) {
  final a = parseVersion(latest);
  final b = parseVersion(current);
  if (a == null || b == null) return false;
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}
