import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/features/auth/presentation/forgot_screen.dart';

import 'support/shell_harness.dart';

void main() {
  testWidgets('forgot password has one code field and sends no otp', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/auth/password/reset/') return {'reset': 'flow-1'};
      if (r.url.path == '/auth/password/reset/confirm/') return <String, Object?>{};
      return null;
    });
    final opener = Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ForgotScreen())),
          child: const Text('open forgot'),
        ),
      ),
    );
    await harness.pump(tester, opener, size: const Size(420, 900));
    await tester.tap(find.text('open forgot'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ali');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(jsonDecode(harness.where('POST', '/auth/password/reset/').single.body), {'login': 'ali'});

    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('Code'), findsOneWidget);
    expect(find.text('Authenticator code'), findsNothing);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'aaaaa-bbbbb');
    await tester.enterText(fields.at(1), 'Fresh-Pass-2026');
    await tester.enterText(fields.at(2), 'Fresh-Pass-2026');
    await tester.ensureVisible(find.text('Change password'));
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();

    final body = jsonDecode(harness.where('POST', '/auth/password/reset/confirm/').single.body) as Map<String, Object?>;
    expect(body, {'reset': 'flow-1', 'code': 'aaaaa-bbbbb', 'password': 'Fresh-Pass-2026', 'password2': 'Fresh-Pass-2026'});
    expect(body.containsKey('otp'), isFalse);
    expect(find.text('open forgot'), findsOneWidget);
    await harness.dispose(tester);
  });
}
