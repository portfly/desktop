import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly/core/platform/update_checker.dart';
import 'package:portfly/core/platform/update_installer.dart';

class FakeProcess implements Process {
  FakeProcess([int code = 0]) : exitCode = Future.value(code);

  @override
  Future<int> exitCode;

  @override
  int get pid => throw UnimplementedError();

  @override
  IOSink get stdin => throw UnimplementedError();

  @override
  Stream<List<int>> get stdout => throw UnimplementedError();

  @override
  Stream<List<int>> get stderr => throw UnimplementedError();

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) => throw UnimplementedError();
}

class Started {
  Started(this.executable, this.arguments, this.mode) : bytes = _snapshot(executable, arguments);

  final String executable;
  final List<String> arguments;
  final ProcessStartMode mode;
  final List<int>? bytes;

  static List<int>? _snapshot(String executable, List<String> arguments) {
    final file = File(executable == 'sh' && arguments.length > 3 ? arguments[3] : executable);
    return file.existsSync() ? file.readAsBytesSync() : null;
  }
}

class Rig {
  Rig(this.tempRoot, {this.exitCode = 0, this.pkexec = true, this.status = 200, List<List<int>>? chunks, this.environment = const {}})
    : chunks = chunks ?? [List.filled(8, 7)];

  final Directory tempRoot;

  final int exitCode;
  final bool pkexec;
  final int status;
  final List<List<int>> chunks;
  final Map<String, String> environment;
  final started = <Started>[];
  final opened = <Uri>[];
  final requests = <http.BaseRequest>[];
  final seen = <(UpdateStage, double?)>[];
  var quits = 0;

  late final installer = UpdateInstaller(
    client: MockClient.streaming((request, _) async {
      requests.add(request);
      return http.StreamedResponse(Stream.fromIterable(status == 200 ? chunks : const []), status);
    }),
    start: (executable, arguments, {mode = ProcessStartMode.normal}) async {
      started.add(Started(executable, arguments, mode));
      return FakeProcess(exitCode);
    },
    open: (url) async {
      opened.add(url);
      return true;
    },
    environment: environment,
    executable: '/opt/portfly/portfly',
    tempRoot: tempRoot,
    hasPkexec: () async => pkexec,
  )..addListener(_record);

  void _record() => seen.add((installer.stage, installer.progress));

  Future<bool> install(AppRelease release) => installer.install(release, quit: () async => quits++);
}

AppRelease releaseOf(String? kind, {String file = 'portfly_1.2.0_amd64.deb', int? size = 8}) =>
    AppRelease(version: '1.2.0', url: Uri.parse('https://portfly.me/releases/$file'), kind: kind, size: size);

List<String> updateFolders(Directory root) => [
  for (final entry in root.listSync())
    if (entry is Directory && entry.path.split(Platform.pathSeparator).last.startsWith('portfly-update')) entry.path,
];

void main() {
  late Directory temp;

  setUp(() async => temp = await Directory.systemTemp.createTemp('portfly-installer-test'));
  tearDown(() async {
    if (temp.existsSync()) await temp.delete(recursive: true);
  });

  group('deb', () {
    test('installs through pkexec, relaunches and quits', () async {
      final rig = Rig(temp);
      expect(await rig.install(releaseOf('linuxDeb')), isTrue);

      expect(rig.started, hasLength(1));
      final run = rig.started.single;
      expect(run.executable, 'sh');
      expect(run.mode, ProcessStartMode.normal);
      expect(run.arguments[0], '-c');
      expect(run.arguments[1], contains('pkexec apt-get install -y "\$1"'));
      expect(run.arguments[1], contains('exec "\$2"'));
      expect(run.arguments[2], 'portfly-update');
      expect(run.arguments[3], endsWith('portfly_1.2.0_amd64.deb'));
      expect(File(run.arguments[3]).parent.parent.path, temp.path);
      expect(run.bytes, List.filled(8, 7));
      expect(run.arguments[4], '/opt/portfly/portfly');
      expect(File(run.arguments[3]).parent.existsSync(), isFalse);
      expect(updateFolders(temp), isEmpty);
      expect(rig.quits, 1);
      expect(rig.opened, isEmpty);
      expect(rig.requests.single.url.toString(), 'https://portfly.me/releases/portfly_1.2.0_amd64.deb');
    });

    test('a cancelled or failed install goes back to idle', () async {
      final rig = Rig(temp, exitCode: 1);
      expect(await rig.install(releaseOf('linuxDeb')), isFalse);
      final run = rig.started.single;
      expect(run.bytes, List.filled(8, 7));
      expect(File(run.arguments[3]).parent.existsSync(), isFalse);
      expect(updateFolders(temp), isEmpty);
      expect(rig.quits, 0);
      expect(rig.installer.stage, UpdateStage.idle);
      expect(rig.installer.progress, isNull);
    });

    test('without pkexec opens the downloaded package', () async {
      final rig = Rig(temp, pkexec: false);
      expect(await rig.install(releaseOf('linuxDeb')), isTrue);
      expect(rig.started, isEmpty);
      expect(rig.quits, 0);
      final url = rig.opened.single;
      expect(url.scheme, 'file');
      expect(url.toFilePath(), endsWith('portfly_1.2.0_amd64.deb'));
      expect(File(url.toFilePath()).parent.parent.path, temp.path);
      expect(File(url.toFilePath()).readAsBytesSync(), List.filled(8, 7));
      expect(rig.installer.stage, UpdateStage.idle);
    });
  });

  test('replaces the AppImage, starts it detached and quits', () async {
    final image = File('${temp.path}/Portfly.AppImage')..writeAsBytesSync([1, 2, 3]);
    final rig = Rig(temp, environment: {'APPIMAGE': image.path});
    expect(await rig.install(releaseOf('linuxAppImage', file: 'Portfly-1.2.0.AppImage')), isTrue);

    expect(image.readAsBytesSync(), List.filled(8, 7));
    expect(image.statSync().mode & 0x49, 0x49);
    expect(File('${image.path}.part').existsSync(), isFalse);
    final run = rig.started.single;
    expect(run.executable, 'sh');
    expect(run.arguments, ['-c', 'sleep 1 && exec "\$1"', 'portfly-update', image.path]);
    expect(run.mode, ProcessStartMode.detached);
    expect(rig.quits, 1);
  });

  test('runs the Windows setup silently, detached, and quits', () async {
    final rig = Rig(temp);
    expect(await rig.install(releaseOf('windowsSetup', file: 'portfly-1.2.0-setup.exe')), isTrue);
    final run = rig.started.single;
    expect(run.executable, endsWith('portfly-1.2.0-setup.exe'));
    expect(File(run.executable).parent.parent.path, temp.path);
    expect(run.bytes, List.filled(8, 7));
    expect(File(run.executable).readAsBytesSync(), List.filled(8, 7));
    expect(run.arguments, ['/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART']);
    expect(run.mode, ProcessStartMode.detached);
    expect(rig.quits, 1);
  });

  for (final kind in ['windowsPortable', 'macDmg', null]) {
    test('$kind opens the download page without downloading', () async {
      final rig = Rig(temp);
      final release = releaseOf(kind, file: 'portfly-1.2.0-portable.zip', size: null);
      expect(await rig.install(release), isTrue);
      expect(rig.opened, [release.url]);
      expect(rig.requests, isEmpty);
      expect(rig.started, isEmpty);
      expect(rig.quits, 0);
      expect(rig.installer.stage, UpdateStage.idle);
    });
  }

  test('reports progress while downloading', () async {
    final image = File('${temp.path}/Portfly.AppImage')..writeAsBytesSync([1]);
    final rig = Rig(temp, environment: {'APPIMAGE': image.path}, chunks: [List.filled(2, 1), List.filled(2, 2), List.filled(4, 3)]);
    expect(await rig.install(releaseOf('linuxAppImage', file: 'Portfly-1.2.0.AppImage')), isTrue);
    expect(rig.seen, [
      (UpdateStage.downloading, 0.0),
      (UpdateStage.downloading, 0.25),
      (UpdateStage.downloading, 0.5),
      (UpdateStage.downloading, 1.0),
      (UpdateStage.installing, null),
    ]);
  });

  test('ignores a second tap while busy', () async {
    final image = File('${temp.path}/Portfly.AppImage')..writeAsBytesSync([1]);
    final rig = Rig(temp, environment: {'APPIMAGE': image.path});
    final first = rig.install(releaseOf('linuxAppImage', file: 'Portfly-1.2.0.AppImage'));
    expect(await rig.install(releaseOf('linuxAppImage', file: 'Portfly-1.2.0.AppImage')), isFalse);
    expect(await first, isTrue);
    expect(rig.requests, hasLength(1));
  });

  group('a broken download', () {
    Future<void> expectFailure(Rig rig, File image) async {
      expect(await rig.install(releaseOf('linuxAppImage', file: 'Portfly-1.2.0.AppImage')), isFalse);
      expect(rig.installer.stage, UpdateStage.idle);
      expect(rig.installer.progress, isNull);
      expect(File('${image.path}.part').existsSync(), isFalse);
      expect(image.readAsBytesSync(), [1, 2, 3]);
      expect(rig.started, isEmpty);
      expect(rig.quits, 0);
    }

    test('with the wrong size is dropped', () async {
      final image = File('${temp.path}/Portfly.AppImage')..writeAsBytesSync([1, 2, 3]);
      await expectFailure(Rig(temp, environment: {'APPIMAGE': image.path}, chunks: [List.filled(5, 9)]), image);
    });

    test('with HTTP 404 is dropped', () async {
      final image = File('${temp.path}/Portfly.AppImage')..writeAsBytesSync([1, 2, 3]);
      await expectFailure(Rig(temp, environment: {'APPIMAGE': image.path}, status: 404), image);
    });

    for (final kind in ['linuxDeb', 'windowsSetup']) {
      for (final (reason, rig) in [
        ('HTTP 404', () => Rig(temp, status: 404)),
        ('the wrong size', () => Rig(temp, chunks: [List.filled(5, 9)])),
      ]) {
        test('of $kind with $reason leaves no update folder behind', () async {
          final run = rig();
          expect(await run.install(releaseOf(kind)), isFalse);
          expect(updateFolders(temp), isEmpty);
          expect(run.started, isEmpty);
          expect(run.opened, isEmpty);
          expect(run.quits, 0);
          expect(run.installer.stage, UpdateStage.idle);
          expect(run.installer.progress, isNull);
        });
      }
    }
  });
  group('cleanUp', () {
    test('removes old update folders with their files and keeps the rest', () async {
      final old = Directory('${temp.path}/portfly-updateAbc12')..createSync();
      File('${old.path}/portfly_1.1.0_amd64.deb').writeAsBytesSync([1, 2]);
      Directory('${old.path}/nested').createSync();
      File('${old.path}/nested/leftover').writeAsBytesSync([3]);
      final bare = Directory('${temp.path}/portfly-update')..createSync();
      final other = Directory('${temp.path}/other-app')..createSync();
      File('${other.path}/keep.txt').writeAsStringSync('keep');
      final looksAlike = File('${temp.path}/portfly-update.log')..writeAsStringSync('log');
      final notPrefix = Directory('${temp.path}/my-portfly-update')..createSync();

      await Rig(temp).installer.cleanUp();

      expect(old.existsSync(), isFalse);
      expect(bare.existsSync(), isFalse);
      expect(updateFolders(temp), isEmpty);
      expect(File('${other.path}/keep.txt').readAsStringSync(), 'keep');
      expect(looksAlike.readAsStringSync(), 'log');
      expect(notPrefix.existsSync(), isTrue);
    });

    test('removes the folder a download left behind', () async {
      final rig = Rig(temp, pkexec: false);
      expect(await rig.install(releaseOf('linuxDeb')), isTrue);
      expect(updateFolders(temp), hasLength(1));
      await rig.installer.cleanUp();
      expect(updateFolders(temp), isEmpty);
      expect(File(rig.opened.single.toFilePath()).existsSync(), isFalse);
    });

    test('does nothing when the temp folder is missing', () async {
      final missing = Directory('${temp.path}/missing');
      await Rig(missing).installer.cleanUp();
      expect(missing.existsSync(), isFalse);
    });
  });
}
