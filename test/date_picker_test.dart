import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/core/widgets/date_picker.dart';

import 'support/shell_harness.dart';

Future<void> open(
  WidgetTester tester,
  void Function(DatePick?) onResult, {
  DateTime? initial,
  DateTime? min,
  DateTime? max,
  DateTime? opensAt,
  String? clearLabel,
  bool showToday = false,
}) async {
  await ShellHarness((r) => null).pump(
    tester,
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async => onResult(
              await showDatePickerSheet(
                context,
                title: 'Pick',
                initial: initial,
                min: min,
                max: max,
                opensAt: opensAt,
                clearLabel: clearLabel,
                showToday: showToday,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('date picker sheet picks a year, a day and can be cleared', (tester) async {
    DatePick? result;
    await open(tester, (r) => result = r, min: DateTime(1900), max: DateTime(2030, 6, 15), initial: DateTime(2000, 3, 10), clearLabel: 'Clear');
    expect(find.text('March 2000'), findsOneWidget);

    await tester.tap(find.text('March 2000'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1995'));
    await tester.pumpAndSettle();
    expect(find.text('March 1995'), findsOneWidget);

    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(result?.value, DateTime(1995, 3, 20));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.value, isNull);
  });

  testWidgets('days outside min and max cannot be picked and navigation stops at the limits', (tester) async {
    DatePick? result;
    await open(tester, (r) => result = r, initial: DateTime(2030, 3, 10), min: DateTime(2030, 3, 8), max: DateTime(2030, 3, 20));

    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(find.text('Pick'), findsOneWidget);
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    expect(find.text('Pick'), findsOneWidget);
    expect(result, isNull);

    await tester.tap(find.bySemanticsLabel('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('March 2030'), findsOneWidget);

    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();
    expect(result?.value, DateTime(2030, 3, 9));
  });

  testWidgets('today button picks today', (tester) async {
    DatePick? result;
    await open(tester, (r) => result = r, showToday: true);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(result?.value, DateUtils.dateOnly(DateTime.now()));
  });

  testWidgets('today button is disabled when today is out of range', (tester) async {
    DatePick? result;
    await open(tester, (r) => result = r, showToday: true, min: DateTime.now().add(const Duration(days: 5)));
    await tester.tap(find.text('Today'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.text('Pick'), findsOneWidget);
  });

  testWidgets('sheet opens at opensAt when there is no initial date', (tester) async {
    await open(tester, (_) {}, opensAt: DateTime(1999, 7, 1), min: DateTime(1900), max: DateTime(2030));
    expect(find.text('July 1999'), findsOneWidget);
  });

  testWidgets('DateField shows a localized label and reports the picked day', (tester) async {
    DateTime? value = DateTime(2030, 3, 10);
    await ShellHarness((r) => null).pump(
      tester,
      StatefulBuilder(
        builder: (context, set) => Scaffold(
          body: DateField(title: 'Issued', value: value, placeholder: 'Select', clearLabel: 'Never', onChanged: (v) => set(() => value = v)),
        ),
      ),
    );
    expect(find.text('Mar 10, 2030'), findsOneWidget);
    await tester.tap(find.text('Mar 10, 2030'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('21'));
    await tester.pumpAndSettle();
    expect(find.text('Mar 21, 2030'), findsOneWidget);

    await tester.tap(find.text('Mar 21, 2030'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Never'));
    await tester.pumpAndSettle();
    expect(value, isNull);
    expect(find.text('Select'), findsOneWidget);
  });
}
