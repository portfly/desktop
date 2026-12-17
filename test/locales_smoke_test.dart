import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/app/app_settings.dart';
import 'package:portfly_app/core/format/dates.dart';
import 'package:portfly_app/core/icons/app_icon.dart';
import 'package:portfly_app/l10n/l10n.dart';

void main() {
  for (final code in AppSettings.languages.keys) {
    testWidgets('$code loads, formats dates and picks a text direction', (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(Localizations.localeOf(captured).languageCode, code);
      expect(captured.l10n.signIn, isNotEmpty);
      expect(captured.formatDate(DateTime(2026, 3, 9)), isNotEmpty);
      expect(captured.timeAgo(DateTime.now().subtract(const Duration(hours: 3))), contains('3'));
      expect(Directionality.of(captured), code == 'ar' ? TextDirection.rtl : TextDirection.ltr);
    });
  }

  testWidgets('non English languages differ from English', (tester) async {
    final english = await AppLocalizations.delegate.load(const Locale('en'));
    for (final code in AppSettings.languages.keys.where((c) => c != 'en')) {
      final other = await AppLocalizations.delegate.load(Locale(code));
      expect(other.signIn, isNot(english.signIn), reason: code);
    }
  });

  test('directional icons are marked for RTL mirroring', () {
    expect(AppIcons.chevronLeft.directional, isTrue);
    expect(AppIcons.chevronRight.directional, isTrue);
    expect(AppIcons.bell.directional, isFalse);
  });
}
