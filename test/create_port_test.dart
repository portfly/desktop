import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/core/widgets/app_text_field.dart';
import 'package:portfly_app/features/ports/presentation/create_port_screen.dart';

import 'support/ports_harness.dart';

const _phone = Size(390, 844);

void main() {
  testWidgets('phone: three steps, then the port is created and opened', (tester) async {
    final harness = PortsHarness((request) => portJson());
    await harness.pump(tester, const CreatePortScreen(), size: _phone);

    expect(find.text('Step 1 of 3'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Mobile redesign');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);

    await tester.tap(find.text('\$500'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 3'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Designer');
    await tester.pump();
    await tester.ensureVisible(find.text('Create port'));
    await tester.tap(find.text('Create port'));
    await tester.pumpAndSettle();

    final post = harness.requests.singleWhere((r) => r.method == 'POST');
    final body = jsonDecode(post.body) as Map<String, Object?>;
    expect(body['name'], 'Mobile redesign');
    expect(body['budget'], '500');
    expect(body['visibility'], 'public');
    expect(body['roles'], ['Designer']);
    expect(harness.services!.portsChanged.value, 1);
    expect(find.text('port page'), findsOneWidget);
  });

  testWidgets('a field error returns to its step', (tester) async {
    final harness = PortsHarness((request) => jsonResponse({'budget': ['Too low']}, 400));
    await harness.pump(tester, const CreatePortScreen(), size: _phone);

    await tester.enterText(find.byType(TextField).first, 'Mobile redesign');
    await tester.pump();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Create port'));
    await tester.pumpAndSettle();

    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.descendant(of: find.byType(AppFormField), matching: find.text('Too low')), findsOneWidget);
  });

  testWidgets('wide screen shows one form with a live preview', (tester) async {
    final harness = PortsHarness((request) => portJson());
    await harness.pump(tester, const CreatePortScreen(), size: const Size(1280, 900));

    expect(find.text('Next'), findsNothing);
    expect(find.text('Preview'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Landing page');
    await tester.pump();
    expect(find.text('Landing page'), findsWidgets);
  });

  testWidgets('leaving a filled form asks first', (tester) async {
    final harness = PortsHarness((request) => portJson());
    await harness.pump(tester, const CreatePortScreen(), size: _phone);

    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Back').first);
    await tester.pumpAndSettle();
    expect(find.text('Discard this port?'), findsOneWidget);
  });
}
