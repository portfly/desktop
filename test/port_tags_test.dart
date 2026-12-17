import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/core/widgets/app_text_field.dart';
import 'package:portfly_app/core/widgets/selection.dart';
import 'package:portfly_app/features/ports/data/port_models.dart';
import 'package:portfly_app/features/ports/data/ports_api.dart';
import 'package:portfly_app/features/ports/presentation/create_port_screen.dart';
import 'package:portfly_app/features/ports/presentation/port_screen.dart';
import 'package:portfly_app/features/ports/presentation/widgets/port_tags.dart';
import 'package:portfly_app/app/app_services.dart';

import 'support/ports_harness.dart';

const _wide = Size(1280, 1600);

Finder _field(PortTagKind kind) => find.byWidgetPredicate((w) => w is PortTagField && w.kind == kind);

Finder _input(PortTagKind kind) => find.descendant(of: _field(kind), matching: find.byType(TextField));

Finder _chip(String name) => find.widgetWithText(PresetButton, name);

Future<void> _type(WidgetTester tester, PortTagKind kind, String text) async {
  await tester.ensureVisible(_input(kind));
  await tester.enterText(_input(kind), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

class _Host extends StatefulWidget {
  const _Host(this.initial);

  final List<PortTag> initial;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<PortTag> _value = widget.initial;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PortTagField(
      kind: PortTagKind.professions,
      api: PortsApi(AppServicesScope.of(context).api),
      value: _value,
      onChanged: (v) => setState(() => _value = v),
    ),
  );
}

void main() {
  testWidgets('a new port is sent with the picked professions and skills', (tester) async {
    final harness = PortsHarness(
      (request) => switch (request.url.path) {
        '/reference/professions/' => [tagJson(4, 'Designer')],
        '/reference/skills/' => page([tagJson(9, 'Figma'), tagJson(10, 'Flutter')]),
        _ => portJson(),
      },
    );
    await harness.pump(tester, const CreatePortScreen(), size: _wide);
    await tester.enterText(find.byType(TextField).first, 'Mobile redesign');

    await _type(tester, PortTagKind.professions, 'des');
    await tester.tap(find.text('Designer'));
    await tester.pumpAndSettle();
    expect(_chip('Designer'), findsOneWidget);

    await _type(tester, PortTagKind.skills, 'f');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_chip('Figma'), findsOneWidget);
    expect(_chip('Flutter'), findsNothing);

    await tester.ensureVisible(find.text('Create port'));
    await tester.tap(find.text('Create port'));
    await tester.pumpAndSettle();

    final search = harness.requests.firstWhere((r) => r.url.path == '/reference/skills/');
    expect(search.url.queryParameters['search'], 'f');
    final body = jsonDecode(harness.requests.singleWhere((r) => r.method == 'POST').body) as Map<String, Object?>;
    expect(body['profession_ids'], [4]);
    expect(body['skill_ids'], [9]);
  });

  testWidgets('a picked tag leaves the results, and the field stops at the limit', (tester) async {
    final harness = PortsHarness((request) => [tagJson(1, 'Alpha'), tagJson(2, 'Beta'), tagJson(3, 'Gamma')]);
    await harness.pump(tester, _Host([PortTag(tagJson(1, 'Alpha')), PortTag(tagJson(5, 'Delta'))]));

    await _type(tester, PortTagKind.professions, 'a');
    expect(find.text('Alpha'), findsOneWidget);
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(find.text('At most 3 professions'), findsOneWidget);
    expect(tester.widget<AppTextField>(find.byType(AppTextField)).readOnly, isTrue);

    await tester.tap(_chip('Delta'));
    await tester.pumpAndSettle();
    expect(find.text('Delta'), findsNothing);
    expect(find.text('Add more…'), findsOneWidget);
  });

  testWidgets('no match and a failed search read differently', (tester) async {
    var fail = false;
    final harness = PortsHarness((request) => fail ? jsonResponse({'detail': 'Search is down'}, 500) : <Object?>[]);
    await harness.pump(tester, const _Host([]));

    await _type(tester, PortTagKind.professions, 'zzz');
    expect(find.text('No professions match “zzz”'), findsOneWidget);

    fail = true;
    await _type(tester, PortTagKind.professions, 'zzzz');
    expect(find.textContaining('No professions match'), findsNothing);
    expect(find.descendant(of: find.byType(PortTagField), matching: find.byType(Text)), findsWidgets);
  });

  testWidgets('settings save the tags and settle even when the server reorders them', (tester) async {
    final tags = [tagJson(9, 'Figma'), tagJson(2, 'Branding')];
    var saved = false;
    final harness = PortsHarness(
      (request) => switch ((request.method, request.url.path)) {
        ('GET', '/reference/skills/') => page([tagJson(2, 'Branding')]),
        ('PATCH', _) => () {
          saved = true;
          return portJson(skills: tags.reversed.toList());
        }(),
        (_, '/ports/abcdefghijk/') => portJson(skills: saved ? tags.reversed.toList() : [tags.first]),
        _ => page([]),
      },
    );
    await harness.pump(
      tester,
      const PortScreen(uid: 'abcdefghijk', tab: 'settings'),
      size: _wide,
    );
    expect(find.text('Save'), findsNothing);

    await _type(tester, PortTagKind.skills, 'bra');
    await tester.tap(find.text('Branding'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final body = jsonDecode(harness.requests.singleWhere((r) => r.method == 'PATCH').body) as Map<String, Object?>;
    expect(body['skill_ids'], [9, 2]);
    expect(body['profession_ids'], <Object?>[]);
    expect(find.text('Save'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a closed port shows its tags without a search field', (tester) async {
    final harness = PortsHarness((request) => request.url.path == '/ports/abcdefghijk/' ? portJson(status: 'done', skills: [tagJson(9, 'Figma')]) : page([]));
    await harness.pump(
      tester,
      const PortScreen(uid: 'abcdefghijk', tab: 'settings'),
      size: _wide,
    );

    expect(find.descendant(of: _field(PortTagKind.skills), matching: find.text('Figma')), findsOneWidget);
    expect(_input(PortTagKind.skills), findsNothing);
  });

  testWidgets('a visitor sees professions and skills under the roles', (tester) async {
    final harness = PortsHarness(
      (request) =>
          request.url.path == '/ports/abcdefghijk/' ? portJson(role: null, professions: [tagJson(4, 'UX designer')], skills: [tagJson(9, 'Figma')]) : page([]),
    );
    await harness.pump(tester, const PortScreen(uid: 'abcdefghijk'));

    for (final text in ['Professions', 'UX designer', 'Skills', 'Figma']) {
      expect(find.text(text), findsOneWidget);
    }
  });
}
