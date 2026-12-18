import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly/app/shell/top_bar_tools.dart';
import 'package:portfly/core/platform/update_checker.dart';
import 'package:portfly/core/platform/update_installer.dart';
import 'package:portfly/core/widgets/app_icon_button.dart';

import 'support/shell_harness.dart';

Map<String, Object?> releaseJson(String version, {String url = '/releases/portfly_1.2.0-5_amd64.deb', Map<String, Object?>? files}) => {
  'release': {
    'version': version,
    'published_at': '2030-01-01T10:00:00Z',
    'files':
        files ??
        {
          'linuxDeb': {'url': url, 'size': 1},
        },
  },
};

void main() {
  test('compares versions by number', () {
    expect(isNewerVersion('1.0.1', '1.0.0'), isTrue);
    expect(isNewerVersion('1.10.0', '1.9.9'), isTrue);
    expect(isNewerVersion('2.0.0', '1.9.9'), isTrue);
    expect(isNewerVersion('1.0.1', '1.0.1'), isFalse);
    expect(isNewerVersion('1.0.0', '1.0.1'), isFalse);
    expect(isNewerVersion('', '1.0.1'), isFalse);
  });

  group('check', () {
    Future<UpdateChecker> run(Object? reply, {String current = '1.0.1', String kind = 'linuxDeb'}) async {
      final checker = UpdateChecker(client: MockClient((_) async => reply is http.Response ? reply : jsonReply(reply)));
      await checker.check(current: current, fileKey: kind);
      return checker;
    }

    test('offers the file for this computer', () async {
      expect((await run(releaseJson('1.2.0'))).value!.url.toString(), 'https://portfly.me/releases/portfly_1.2.0-5_amd64.deb');
      expect((await run(releaseJson('1.2.0', url: 'https://example.com/a.deb'))).value!.url.toString(), 'https://example.com/a.deb');
    });

    test('reads the install kind and size of the file', () async {
      final files = {
        'linuxDeb': {'url': '/releases/portfly_1.2.0_amd64.deb', 'size': 41000000},
        'linuxAppImage': {'url': '/releases/Portfly-1.2.0.AppImage', 'size': 52000000},
        'windowsSetup': {'url': '/releases/portfly-1.2.0-setup.exe', 'size': 30000000},
        'windowsPortable': {'url': '/releases/portfly-1.2.0-portable.zip'},
      };
      for (final kind in ['linuxDeb', 'linuxAppImage', 'windowsSetup']) {
        final release = (await run(releaseJson('1.2.0', files: files), kind: kind)).value!;
        expect(release.kind, kind);
        expect(release.size, (files[kind]!['size'] as int));
        expect(release.url.toString(), 'https://portfly.me${files[kind]!['url']}');
      }
      final portable = (await run(releaseJson('1.2.0', files: files), kind: 'windowsPortable')).value!;
      expect(portable.kind, 'windowsPortable');
      expect(portable.size, isNull);
    });

    test('falls back to the download page', () async {
      final release = (await run(releaseJson('1.2.0'), kind: 'macDmg')).value!;
      expect(release.url.toString(), 'https://portfly.me/download');
      expect(release.kind, isNull);
      expect(release.size, isNull);
    });

    test('is quiet when up to date, dismissed or unreachable', () async {
      expect((await run(releaseJson('1.0.1'))).value, isNull);
      expect((await run({'release': null})).value, isNull);
      expect((await run(http.Response('', 502))).value, isNull);
      expect((await run(http.Response('<html>', 200))).value, isNull);

      final checker = await run(releaseJson('1.2.0'));
      checker.dismiss();
      await checker.check(current: '1.0.1', fileKey: 'linuxDeb');
      expect(checker.value, isNull);
    });
  });

  group('update button', () {
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final page = AppRelease(version: '1.2.0', url: Uri.parse('https://portfly.me/download'));

    List<String> fakeLauncher(WidgetTester tester, {bool opens = true}) {
      final launched = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, (call) async {
        launched.add((call.arguments as Map)['url'] as String);
        return opens;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, null));
      return launched;
    }

    Future<ShellHarness> open(WidgetTester tester, Size size, {AppRelease? release}) async {
      final harness = ShellHarness((r) => r.url.path.endsWith('/unread-count/') ? {'unread': 0} : null);
      await harness.pumpApp(tester, size: size);
      if (release != null) {
        harness.services.updates.value = release;
        await tester.pumpAndSettle();
      }
      return harness;
    }

    testWidgets('is hidden when there is no new version', (tester) async {
      final harness = await open(tester, const Size(1280, 800));
      expect(find.byType(UpdateButton), findsOneWidget);
      expect(find.byTooltip('Upgrade'), findsNothing);
      expect(find.bySemanticsLabel('Upgrade'), findsNothing);
      await harness.dispose(tester);
    });

    for (final size in const [Size(1280, 800), Size(900, 700)]) {
      testWidgets('is an Upgrade icon without the version at ${size.width.round()}px', (tester) async {
        final harness = await open(tester, size, release: page);
        expect(find.byType(UpdateButton), findsOneWidget);
        expect(find.descendant(of: find.byType(UpdateButton), matching: find.byType(AppIconButton)), findsOneWidget);
        expect(find.byTooltip('Upgrade'), findsOneWidget);
        expect(find.bySemanticsLabel('Upgrade'), findsOneWidget);
        expect(find.descendant(of: find.byType(UpdateButton), matching: find.byType(Text)), findsNothing);
        expect(find.textContaining('1.2.0'), findsNothing);
        expect(find.textContaining('Install'), findsNothing);
        expect(tester.takeException(), isNull);

        harness.services.updates.value = null;
        await tester.pumpAndSettle();
        expect(find.byTooltip('Upgrade'), findsNothing);
        await harness.dispose(tester);
      });
    }

    testWidgets('a tap hands the release to the installer', (tester) async {
      final launched = fakeLauncher(tester);
      final harness = await open(tester, const Size(1280, 800), release: page);
      await tester.tap(find.byTooltip('Upgrade'));
      await tester.pumpAndSettle();
      expect(launched, ['https://portfly.me/download']);
      expect(find.textContaining("Couldn't install the update"), findsNothing);
      await harness.dispose(tester);
    });

    Future<void> settleUntil(WidgetTester tester, bool Function() done) async {
      for (var i = 0; i < 200 && !done(); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump();
      }
      expect(done(), isTrue);
    }

    testWidgets('says Downloading… while the size is unknown and returns to Upgrade after a failure', (tester) async {
      final gate = Completer<http.Response>();
      final harness = ShellHarness((r) {
        if (r.url.path.endsWith('.deb')) return gate.future;
        return r.url.path.endsWith('/unread-count/') ? {'unread': 0} : null;
      });
      await harness.pumpApp(tester, size: const Size(1280, 800));
      harness.services.updates.value = AppRelease(version: '1.2.0', url: Uri.parse('https://portfly.me/releases/portfly_1.2.0_amd64.deb'), kind: 'linuxDeb');
      await tester.pumpAndSettle();
      final installer = harness.services.installer;

      await tester.tap(find.byTooltip('Upgrade'));
      await settleUntil(tester, () => installer.stage == UpdateStage.downloading);
      expect(installer.progress, isNull);
      expect(find.byTooltip('Downloading…'), findsOneWidget);
      expect(find.bySemanticsLabel('Downloading…'), findsOneWidget);
      expect(find.descendant(of: find.byType(UpdateButton), matching: find.byType(CircularProgressIndicator)), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Tooltip && (w.message ?? '').contains('%')), findsNothing);
      expect(find.byTooltip('Upgrade'), findsNothing);

      gate.complete(http.Response('', 404));
      await settleUntil(tester, () => installer.stage == UpdateStage.idle);
      expect(find.byTooltip('Upgrade'), findsOneWidget);
      expect(find.byTooltip('Downloading…'), findsNothing);
      expect(find.textContaining("Couldn't install the update"), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
      await harness.dispose(tester);
    });

    testWidgets('a failed install shows a toast', (tester) async {
      final launched = fakeLauncher(tester, opens: false);
      final harness = await open(tester, const Size(900, 700), release: page);
      await tester.tap(find.byTooltip('Upgrade'));
      await tester.pump();
      expect(launched, ['https://portfly.me/download']);
      expect(find.textContaining("Couldn't install the update"), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
      await harness.dispose(tester);
    });
  });
}
