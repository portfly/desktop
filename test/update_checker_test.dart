import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/app/shell/update_banner.dart';
import 'package:portfly_app/core/platform/update_checker.dart';

import 'support/shell_harness.dart';

Map<String, Object?> releaseJson(String version, {String url = '/releases/portfly_1.2.0-5_amd64.deb'}) => {
  'release': {
    'version': version,
    'published_at': '2030-01-01T10:00:00Z',
    'files': {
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

    test('falls back to the download page', () async {
      expect((await run(releaseJson('1.2.0'), kind: 'macDmg')).value!.url.toString(), 'https://portfly.me/download');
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

  for (final size in const [Size(1280, 800), Size(390, 844)]) {
    testWidgets('the banner shows the version and can be closed at ${size.width}', (tester) async {
      final harness = ShellHarness((r) => r.url.path.endsWith('/unread-count/') ? {'unread': 0} : null);
      await harness.pumpApp(tester, size: size);
      expect(find.text('Update'), findsNothing);

      harness.services.updates.value = AppRelease(version: '1.2.0', url: Uri.parse('https://portfly.me/download'));
      await tester.pumpAndSettle();
      expect(find.text('Portfly 1.2.0 is available'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.descendant(of: find.byType(UpdateBanner), matching: find.byTooltip('Later')));
      await tester.pumpAndSettle();
      expect(find.text('Update'), findsNothing);
      await harness.dispose(tester);
    });
  }
}
