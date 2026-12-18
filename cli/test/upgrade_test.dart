import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_cli/src/args.dart';
import 'package:portfly_cli/src/commands/upgrade.dart';
import 'package:portfly_cli/src/context.dart';
import 'package:portfly_cli/src/term.dart';
import 'package:test/test.dart';

void main() {
  late Directory temp;
  late List<String> ran;
  final payload = utf8.encode('new version');

  setUp(() {
    temp = Directory.systemTemp.createTempSync('portfly_upgrade_test');
    ran = [];
  });
  tearDown(() => temp.deleteSync(recursive: true));

  http.Client feed({String latest = '1.0.16', int? size}) => MockClient((request) async {
    if (request.url.path == '/releases/desktop.json') {
      return http.Response(jsonEncode({
        'release': {
          'version': latest,
          'files': {
            for (final kind in ['linuxDeb', 'linuxAppImage', 'windowsSetup', 'windowsPortable', 'macDmg'])
              kind: {'url': '/releases/$kind-file.bin', 'size': size ?? payload.length},
          },
        },
      }), 200);
    }
    return http.Response.bytes(payload, 200);
  });

  Future<int> fakeRun(String exe, List<String> args, {bool detached = false}) async {
    ran.add([exe, ...args, if (detached) '&'].join(' '));
    if (exe == 'sh') return args.last.contains('apt-get') || args.last.contains('sudo') ? 0 : 1;
    return 0;
  }

  Upgrader upgrader({
    String os = 'linux',
    String exe = '/opt/portfly/bin/portfly',
    Map<String, String> env = const {},
    String current = '1.0.15',
    int? size,
    bool running = false,
  }) => Upgrader(
    client: feed(size: size),
    environment: env,
    executable: exe,
    tempRoot: temp,
    run: fakeRun,
    os: os,
    appRunning: () => running,
    current: current,
  );

  Context context([List<String> args = const []]) =>
      Context(Args.parse(args, flags: {'check'}), Term(json: false, noColor: true));

  test('compares versions by number', () {
    expect(isNewerVersion('1.0.16', '1.0.15'), isTrue);
    expect(isNewerVersion('1.0.10', '1.0.9'), isTrue);
    expect(isNewerVersion('1.0.15', '1.0.15'), isFalse);
    expect(isNewerVersion('1.0.15', 'dev'), isFalse);
  });

  test('knows how it was installed', () {
    expect(upgrader().kind, 'linuxDeb');
    expect(upgrader(env: {'APPIMAGE': '/home/me/Portfly.AppImage'}).kind, 'linuxAppImage');
    expect(upgrader(exe: '/home/me/dev/portfly').kind, isNull);
    expect(upgrader(os: 'macos', exe: '/Applications/Portfly.app/Contents/Resources/bin/portfly').kind, 'macDmg');
    final app = Directory('${temp.path}/Portfly')..createSync();
    expect(upgrader(os: 'windows', exe: '${app.path}/bin/portfly.exe').kind, 'windowsPortable');
    File('${app.path}/unins000.exe').writeAsStringSync('');
    expect(upgrader(os: 'windows', exe: '${app.path}/bin/portfly.exe').kind, 'windowsSetup');
  });

  test('--check only reports', () async {
    expect(await runUpgrade(context(['--check']), upgrader()), 0);
    expect(ran, isEmpty);
  });

  test('up to date does nothing', () async {
    expect(await runUpgrade(context(), upgrader(current: '1.0.16')), 0);
    expect(ran, isEmpty);
  });

  test('.deb is installed with sudo apt-get and the running app comes back', () async {
    expect(await runUpgrade(context(), upgrader(running: true)), 0);
    final install = ran.firstWhere((r) => r.startsWith('sudo'));
    expect(install, startsWith('sudo apt-get install -y ${temp.path}/portfly-update'));
    expect(install, endsWith('/linuxDeb-file.bin'));
    expect(ran.last, '/opt/portfly/portfly --hidden &');
    expect(temp.listSync(), isEmpty);
  });

  test('a cut-off download installs nothing', () async {
    await expectLater(runUpgrade(context(), upgrader(size: 999)), throwsA(isA<CliError>()));
    expect(ran.where((r) => r.startsWith('sudo')), isEmpty);
    expect(temp.listSync(), isEmpty);
  });

  test('AppImage is replaced in place', () async {
    final image = File('${temp.path}/Portfly.AppImage')..writeAsStringSync('old');
    expect(await runUpgrade(context(), upgrader(env: {'APPIMAGE': image.path})), 0);
    expect(image.readAsStringSync(), 'new version');
    expect(ran, ['chmod 755 ${image.path}.part']);
  });

  test('Windows runs the installer silently in the background', () async {
    final app = Directory('${temp.path}/Portfly')..createSync();
    File('${app.path}/unins000.exe').writeAsStringSync('');
    expect(await runUpgrade(context(), upgrader(os: 'windows', exe: '${app.path}/bin/portfly.exe')), 0);
    expect(ran.single, endsWith('windowsSetup-file.bin /VERYSILENT /SUPPRESSMSGBOXES /NORESTART &'));
  });

  test('a copy that cannot upgrade itself only points to the download page', () async {
    expect(await runUpgrade(context(), upgrader(os: 'windows', exe: '${temp.path}/x/bin/portfly.exe')), 0);
    expect(await runUpgrade(context(), upgrader(exe: '/home/me/dev/portfly')), 0);
    expect(ran, isEmpty);
  });
}
