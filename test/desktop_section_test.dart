import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly/core/platform/autostart.dart';
import 'package:portfly/core/storage/key_value_store.dart';
import 'package:portfly/features/settings/presentation/desktop_section.dart';

import 'support/shell_harness.dart';

class FakeAutostart implements Autostart {
  FakeAutostart(this.value);

  bool? value;

  @override
  Future<bool?> isEnabled() async => value;

  @override
  Future<void> setEnabled(bool next) async => value = next;

  @override
  Future<void> setUp(KeyValueStore storage) async {}

  @override
  Future<void> refresh() async {}
}

void main() {
  testWidgets('switches notifications and opening with the computer', (tester) async {
    final harness = ShellHarness((_) => null);
    final autostart = FakeAutostart(false);
    await harness.pump(tester, Scaffold(body: DesktopSection(autostart: autostart)));

    expect(find.text('Keep running after closing'), findsNothing);
    await tester.tap(find.text('Show notifications on the screen'));
    await tester.tap(find.text('Open when the computer starts'));
    await tester.pumpAndSettle();
    expect(harness.services.settings.systemNotifications, isFalse);
    expect(autostart.value, isTrue);
    await harness.dispose(tester);
  });

  testWidgets('hides autostart where the system has none', (tester) async {
    final harness = ShellHarness((_) => null);
    await harness.pump(tester, Scaffold(body: DesktopSection(autostart: FakeAutostart(null))));
    expect(find.text('Open when the computer starts'), findsNothing);
    await harness.dispose(tester);
  });
}
