import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly/core/theme/app_theme.dart';
import 'package:portfly/core/widgets/app_menu.dart';

import 'support/app_menu.dart';

const _topBar = 100.0;
const _items = [AppMenuItem(value: 'copy', label: 'Copy'), AppMenuItem(value: 'delete', label: 'Delete', danger: true)];

Future<void> pumpNested(WidgetTester tester, Widget Function(BuildContext context) page) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Column(
          children: [
            const SizedBox(height: _topBar),
            Expanded(
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (context) => Material(child: page(context))),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Offset panelTopLeft(WidgetTester tester) => tester.getTopLeft(appMenu);

void main() {
  testWidgets('menu opened from a nested navigator lands at the clicked point', (tester) async {
    const at = Offset(200, 150);
    await pumpNested(
      tester,
      (context) => Align(
        alignment: Alignment.topLeft,
        child: TextButton(onPressed: () => showAppMenu<String>(context, items: _items, at: at), child: const Text('open')),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(inMenu('Copy'), findsOneWidget);
    final topLeft = panelTopLeft(tester);
    expect(topLeft.dx, moreOrLessEquals(at.dx, epsilon: 1));
    expect(topLeft.dy, moreOrLessEquals(at.dy + 4, epsilon: 1));
    expect(tester.getTopLeft(inMenu('Copy')).dy, lessThan(at.dy + _topBar));
  });

  testWidgets('menu anchored to a button in a nested navigator opens right under it', (tester) async {
    await pumpNested(
      tester,
      (context) => Padding(
        padding: const EdgeInsets.only(left: 120, top: 40),
        child: Align(
          alignment: Alignment.topLeft,
          child: Builder(
            builder: (button) => TextButton(onPressed: () => showAppMenu<String>(button, items: _items, anchor: anchorOf(button)), child: const Text('open')),
          ),
        ),
      ),
    );
    final button = tester.getRect(find.byType(TextButton));
    expect(button.top, moreOrLessEquals(_topBar + 40, epsilon: 1));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final topLeft = panelTopLeft(tester);
    expect(topLeft.dx, moreOrLessEquals(button.left, epsilon: 1));
    expect(topLeft.dy, moreOrLessEquals(button.bottom + 4, epsilon: 1));
  });
}
