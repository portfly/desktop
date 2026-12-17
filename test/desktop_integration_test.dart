import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/testing.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/app/desktop_integration.dart';
import 'package:portfly_app/core/platform/autostart.dart';
import 'package:portfly_app/core/platform/system_tray.dart';
import 'package:portfly_app/core/platform/window_mode.dart';

import 'desktop_alerts_test.dart' show FakeNotifier;
import 'support/memory_store.dart';
import 'support/shell_harness.dart' show jsonReply;

class FakeWindow extends NoopWindowMode {
  final calls = <String>[];

  @override
  Future<void> show({String? token}) async => calls.add('show');

  @override
  Future<void> hide() async => calls.add('hide');

  @override
  Future<void> quit() async => calls.add('quit');
}

class FakeTray implements SystemTray {
  FakeTray(bool available) : available = ValueNotifier(available);

  @override
  final ValueNotifier<bool> available;
  bool unread = false;
  late VoidCallback quit;
  late void Function(String? token) open;

  @override
  Future<void> start({required void Function(String? token) onOpen, required VoidCallback onQuit}) async {
    open = onOpen;
    quit = onQuit;
  }

  @override
  Future<void> update({required bool unread, required TrayLabels labels}) async => this.unread = unread;

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(AppServices, FakeWindow, FakeTray, FakeNotifier)> build({bool trayAvailable = true}) async {
    final window = FakeWindow();
    final tray = FakeTray(trayAvailable);
    final notifier = FakeNotifier();
    final services = AppServices.create(
      storage: MemoryStore(),
      baseUrl: 'http://x',
      window: window,
      deviceLanguage: 'en',
      httpClient: MockClient((_) async => jsonReply({})),
    );
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
    );
    await DesktopIntegration(services, tray: tray, notifier: notifier).start(router);
    return (services, window, tray, notifier);
  }

  test('closing keeps the app in the tray and explains it once', () async {
    final (services, window, _, notifier) = await build();
    await services.window.onCloseRequest!();
    await services.window.onCloseRequest!();
    expect(window.calls, ['hide', 'hide']);
    expect(notifier.shown.map((n) => n.title), ['Portfly is still running']);
  });

  test('closing quits when there is no tray or the setting is off', () async {
    final (services, window, _, _) = await build(trayAvailable: false);
    await services.window.onCloseRequest!();
    expect(window.calls, ['quit']);

    final (other, otherWindow, _, _) = await build();
    other.settings.keepInTray = false;
    await other.window.onCloseRequest!();
    expect(otherWindow.calls, ['quit']);
  });

  test('the tray opens, quits and shows unread items', () async {
    final (services, window, tray, _) = await build();
    expect(tray.unread, isFalse);
    services.setUnreadMessages({5: 2});
    expect(tray.unread, isTrue);
    services.setUnreadMessages({});
    expect(tray.unread, isFalse);

    tray.open(null);
    tray.quit();
    await pumpEventQueue();
    expect(window.calls, ['show', 'quit']);
  });

  test('the autostart entry quotes the path', () {
    expect(autostartEntry('/opt/portfly_app/portfly_app'), contains('Exec="/opt/portfly_app/portfly_app" --hidden\n'));
    expect(autostartEntry(r'/home/a b/100%$x'), contains(r'Exec="/home/a b/100%%\\$x" --hidden'));
  });
}
