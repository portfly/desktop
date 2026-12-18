import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly/core/widgets/app_button.dart';
import 'package:portfly/core/widgets/app_modal.dart';
import 'package:portfly/core/widgets/sheet_select.dart';
import 'package:portfly/features/settings/presentation/plan_sheet.dart';
import 'package:portfly/features/settings/presentation/profile_settings_screen.dart';
import 'package:portfly/features/settings/presentation/security_screen.dart';
import 'package:portfly/features/settings/presentation/settings_screen.dart';
import 'package:portfly/features/settings/presentation/storage_screen.dart';

import 'support/shell_harness.dart';

Map<String, Object?> sessionJson(String id, {bool current = false, String platform = 'Chrome on Linux'}) => {
  'id': id,
  'platform': platform,
  'ip': '1.2.3.4',
  'country': 'UZ',
  'is_mobile': false,
  'created': '2030-01-01T10:00:00Z',
  'last_active': '2030-01-02T10:00:00Z',
  'current': current,
  'trusted_at': '2000-01-01T10:00:00Z',
};

Object? securityApi(http.Request r) {
  switch (r.url.path) {
    case '/auth/sessions/':
      return [sessionJson('a', current: true), sessionJson('b', platform: 'Firefox on Android')];
    case '/auth/activity/':
      return [
        {
          'kind': 'login',
          'when': '2030-01-02T10:00:00Z',
          'platform': 'Chrome on Linux',
          'ip': '1.2.3.4',
          'country': 'UZ',
          'is_mobile': false,
          'result': 'success',
        },
        {'kind': 'reset', 'when': '2030-01-01T10:00:00Z', 'platform': '', 'ip': '', 'country': '', 'is_mobile': false, 'result': 'failed'},
      ];
  }
  return null;
}

Object? storageApi(http.Request r) {
  if (r.url.path == '/ports/storage/') {
    return {
      'used': 3145728,
      'limit': 5242880,
      'ports': [
        {'uid': 'abcdefghijk', 'name': 'Old site', 'status': 'done', 'documents': 2, 'documents_bytes': 3145728, 'images_bytes': 0, 'total': 3145728},
      ],
    };
  }
  if (r.url.path == '/config/') {
    return {
      'plans': {
        'free': {'daily_ports': 3, 'storage_bytes': 5242880, 'portfolio_analytics_sources': false, 'portfolio_analytics_days': 30},
        'premium': {'daily_ports': null, 'storage_bytes': 104857600, 'portfolio_analytics_sources': true, 'portfolio_analytics_days': 365},
      },
    };
  }
  return null;
}

const tall = Size(420, 2000);

void main() {
  testWidgets('SettingsScreen shows the account, links to sections and switches language', (tester) async {
    final harness = ShellHarness((r) => null);
    await harness.pump(tester, const SettingsScreen());

    expect(find.text('Ali Karimov'), findsOneWidget);
    expect(find.text('@ali'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);

    await tester.tap(find.text('Security'));
    await tester.pumpAndSettle();
    expect(find.text('security page'), findsOneWidget);
  });

  testWidgets('SettingsScreen language change reaches the account', (tester) async {
    final harness = ShellHarness((r) => null);
    await harness.pump(tester, const SettingsScreen(), size: tall);

    await tester.tap(find.byType(FieldTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    expect(harness.services.settings.locale, const Locale('ru'));
    expect(jsonDecode(harness.where('PATCH', '/auth/me/').single.body), {'language': 'ru'});
  });

  testWidgets('SettingsScreen language field opens a menu and picks a language', (tester) async {
    final harness = ShellHarness((r) => null);
    await harness.pump(tester, const SettingsScreen(), size: tall);

    expect(find.byType(FieldTile), findsOneWidget);
    expect(find.descendant(of: find.byType(FieldTile), matching: find.text('English')), findsOneWidget);
    expect(find.text("O'zbekcha"), findsNothing);

    await tester.tap(find.byType(FieldTile));
    await tester.pumpAndSettle();
    expect(find.text("O'zbekcha"), findsOneWidget);
    expect(find.text('한국어'), findsOneWidget);

    await tester.tap(find.text("O'zbekcha"));
    await tester.pumpAndSettle();

    expect(harness.services.settings.locale, const Locale('uz'));
    expect(find.text('한국어'), findsNothing);
    expect(find.descendant(of: find.byType(FieldTile), matching: find.text("O'zbekcha")), findsOneWidget);
  });

  testWidgets('SettingsScreen shows the app version at the very end', (tester) async {
    final harness = ShellHarness((r) => null);
    await harness.pump(tester, const SettingsScreen(), size: tall);
    expect(find.textContaining('Version '), findsNothing);

    harness.services.updates.version.value = '1.0.12';
    await tester.pumpAndSettle();

    final version = find.text('Version 1.0.12');
    expect(version, findsOneWidget);
    final language = tester.getRect(find.byType(FieldTile));
    expect(tester.getTopLeft(version).dy, greaterThan(language.bottom));
  });

  testWidgets('SettingsScreen shows plan usage and the Free vs Premium table', (tester) async {
    final harness = ShellHarness((r) {
      if (r.url.path == '/auth/me/usage/') return {'daily_ports': 3, 'daily_requests': 1};
      return storageApi(r);
    });
    await harness.pump(tester, const SettingsScreen());

    await tester.tap(find.text('Plan and limits'));
    await tester.pumpAndSettle();

    expect(find.text('Your plan'), findsOneWidget);
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Unlimited'), findsWidgets);
    expect(find.text('5 MB'), findsOneWidget);
    expect(find.text('30 days'), findsOneWidget);
    expect(find.text('Old site'), findsNothing);

    await tester.tap(find.descendant(of: find.byType(UsageBar), matching: find.text('Storage')));
    await tester.pumpAndSettle();
    expect(find.text('storage page'), findsOneWidget);
  });

  testWidgets('SettingsScreen links to the storage page', (tester) async {
    final harness = ShellHarness((r) => null);
    await harness.pump(tester, const SettingsScreen(), size: tall);

    await tester.tap(find.text('Storage'));
    await tester.pumpAndSettle();
    expect(find.text('storage page'), findsOneWidget);
  });

  testWidgets('StorageScreen shows the total and storage by port', (tester) async {
    final harness = ShellHarness(storageApi);
    await harness.pump(tester, const StorageScreen(), size: tall);

    expect(find.text('3 MB'), findsWidgets);
    expect(find.text('of 5 MB'), findsOneWidget);
    expect(find.text('Premium gives you 100 MB.'), findsOneWidget);
    expect(find.text('STORAGE BY PORT'), findsOneWidget);
    expect(find.text('Old site'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('2 files · 3 MB'), findsOneWidget);

    await tester.tap(find.text('Old site'));
    await tester.pumpAndSettle();
    expect(find.text('port abcdefghijk tab=documents'), findsOneWidget);
  });

  testWidgets('StorageScreen shows the empty state without files', (tester) async {
    final harness = ShellHarness((r) => r.url.path == '/ports/storage/' ? {'used': 0, 'limit': 5242880, 'ports': []} : storageApi(r));
    await harness.pump(tester, const StorageScreen(), size: tall);

    expect(find.text('No files yet'), findsOneWidget);
    expect(find.text('STORAGE BY PORT'), findsNothing);
  });

  testWidgets('ProfileSettingsScreen saves the edited profile and reloads the account', (tester) async {
    final harness = ShellHarness((r) => null, account: accountJson(extra: {'bio': 'Old bio', 'birthday': '1995-03-20'}));
    await harness.pump(tester, const ProfileSettingsScreen(), size: tall);

    expect(find.text('Mar 20, 1995'), findsOneWidget);
    expect(find.text('Asia/Tashkent'.replaceAll('_', ' ')), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Alisher');
    await tester.enterText(find.byType(TextField).at(2), 'New bio');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final body = jsonDecode(harness.where('PATCH', '/auth/me/').single.body) as Map;
    expect(body['first_name'], 'Alisher');
    expect(body['last_name'], 'Karimov');
    expect(body['bio'], 'New bio');
    expect(body['birthday'], '1995-03-20');
    expect(body['timezone'], 'Asia/Tashkent');
    expect(harness.where('GET', '/auth/me/').length, greaterThanOrEqualTo(2));
  });

  testWidgets('ProfileSettingsScreen locks the name of a verified account and toggles open to work', (tester) async {
    final harness = ShellHarness((r) => null, account: accountJson(extra: {'is_verified': true}));
    await harness.pump(tester, const ProfileSettingsScreen(), size: tall);

    expect(find.text('Verified with your documents — contact support to change your name.'), findsOneWidget);

    await tester.tap(find.text('Open to work'));
    await tester.pumpAndSettle();
    expect(jsonDecode(harness.where('PATCH', '/auth/me/').first.body), {'is_hiring': false});

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = jsonDecode(harness.where('PATCH', '/auth/me/').last.body) as Map;
    expect(saved.containsKey('first_name'), isFalse);
    expect(saved['bio'], '');
  });

  testWidgets('ProfileSettingsScreen shows the username and changes it with the password', (tester) async {
    final harness = ShellHarness((r) => r.url.path == '/auth/me/username/' ? accountJson() : null);
    await harness.pump(tester, const ProfileSettingsScreen(), size: tall);

    expect(find.text('@ali'), findsOneWidget);
    expect(find.text('You can change it once a month.'), findsOneWidget);
    final reloads = harness.where('GET', '/auth/me/').length;

    await tester.tap(find.widgetWithText(AppButton, 'Change'));
    await tester.pumpAndSettle();
    expect(find.byType(AppModal), findsOneWidget);
    expect(find.text('You can change it once a month. Links with your old username will stop working.'), findsOneWidget);

    final fields = find.descendant(of: find.byType(AppModal), matching: find.byType(TextField));
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), ' @new_ali ');
    await tester.enterText(fields.at(1), 'secret-pass ');
    await tester.tap(find.widgetWithText(AppButton, 'Change username'));
    await tester.pumpAndSettle();

    final confirm = find.ancestor(of: find.text("You won't be able to change it again for 30 days."), matching: find.byType(AppModal));
    expect(confirm, findsOneWidget);
    expect(find.text('Change username to @new_ali?'), findsOneWidget);
    expect(harness.where('POST', '/auth/me/username/'), isEmpty);

    await tester.tap(find.descendant(of: confirm, matching: find.widgetWithText(AppButton, 'Cancel')));
    await tester.pumpAndSettle();
    expect(confirm, findsNothing);
    expect(find.byType(AppModal), findsOneWidget);
    expect(tester.widget<TextField>(fields.at(0)).controller?.text, ' @new_ali ');
    expect(harness.where('POST', '/auth/me/username/'), isEmpty);

    await tester.tap(find.widgetWithText(AppButton, 'Change username'));
    await tester.pumpAndSettle();
    expect(harness.where('POST', '/auth/me/username/'), isEmpty);
    await tester.tap(find.descendant(of: confirm, matching: find.widgetWithText(AppButton, 'Change username')));
    await tester.pumpAndSettle();

    expect(jsonDecode(harness.where('POST', '/auth/me/username/').single.body), {'username': '@new_ali', 'password': 'secret-pass '});
    expect(find.byType(AppModal), findsNothing);
    expect(find.text('Username changed.'), findsOneWidget);
    expect(harness.where('GET', '/auth/me/').length, greaterThan(reloads));
  });

  for (final (name, extra, hint) in [
    ('a verified account', {'is_verified': true}, "Verified accounts can't change their username."),
    ('a username changed this month', {'username_change_at': '2030-06-15T10:00:00Z'}, 'You can change it again on'),
  ]) {
    testWidgets('ProfileSettingsScreen disables Change for $name', (tester) async {
      final harness = ShellHarness((r) => null, account: accountJson(extra: extra));
      await harness.pump(tester, const ProfileSettingsScreen(), size: tall);

      final change = find.widgetWithText(AppButton, 'Change');
      expect(tester.widget<AppButton>(change).onPressed, isNull);
      expect(find.textContaining(hint), findsOneWidget);

      await tester.tap(change, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(AppModal), findsNothing);
      expect(harness.where('POST', '/auth/me/username/'), isEmpty);
    });
  }

  testWidgets('SecurityScreen lists sessions and activity and signs a device out', (tester) async {
    final harness = ShellHarness(securityApi);
    await harness.pump(tester, const SecurityScreen(), size: tall);

    expect(find.text('Signed in on 2 devices'), findsOneWidget);
    expect(find.text('Chrome on Linux'), findsWidgets);
    expect(find.text('This device'), findsOneWidget);
    expect(find.text('Password reset'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);

    await tester.tap(find.widgetWithText(GestureDetector, 'Sign out').first);
    await tester.pumpAndSettle();
    expect(find.text('Sign out Firefox on Android?'), findsOneWidget);
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(harness.where('DELETE', '/auth/sessions/b/'), hasLength(1));
  });

  testWidgets('SecurityScreen changes the password', (tester) async {
    final harness = ShellHarness((r) => r.url.path == '/auth/password/' ? http.Response('', 204) : securityApi(r));
    await harness.pump(tester, const SecurityScreen(), size: tall);

    await tester.tap(find.text('Change password').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'old-pass');
    await tester.enterText(find.byType(TextField).at(1), 'new-pass-1');
    await tester.enterText(find.byType(TextField).at(2), 'new-pass-1');
    await tester.tap(find.text('Change password').last);
    await tester.pumpAndSettle();

    expect(jsonDecode(harness.where('POST', '/auth/password/').single.body), {'old_password': 'old-pass', 'password': 'new-pass-1', 'password2': 'new-pass-1'});
    expect(find.text('Password changed. Other devices were signed out.'), findsOneWidget);
  });

  testWidgets('SecurityScreen shows server errors inside the password sheet', (tester) async {
    final harness = ShellHarness(
      (r) => r.url.path == '/auth/password/'
          ? jsonReply({
              'old_password': ['An error occurred with the password.'],
            }, 400)
          : securityApi(r),
    );
    await harness.pump(tester, const SecurityScreen(), size: tall);

    await tester.tap(find.text('Change password').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'wrong');
    await tester.tap(find.text('Change password').last);
    await tester.pumpAndSettle();

    expect(find.text('An error occurred with the password.'), findsWidgets);
    expect(find.text('Change password'), findsWidgets);
  });

  testWidgets('SecurityScreen sets up the authenticator app and shows recovery codes', (tester) async {
    final svg = Uri.encodeComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><rect width="10" height="10"/></svg>');
    final harness = ShellHarness((r) {
      switch (r.url.path) {
        case '/auth/2fa/totp/':
          return {'secret': 'JBSWY3DPEHPK3PXP', 'uri': 'otpauth://totp/Portfly:ali?secret=JBSWY3DPEHPK3PXP', 'qr': 'data:image/svg+xml;charset=utf-8,$svg'};
        case '/auth/2fa/totp/enable/':
          return {
            'recovery_codes': ['aaaa-1111', 'bbbb-2222'],
          };
      }
      return securityApi(r);
    });
    await harness.pump(tester, const SecurityScreen(), size: tall);

    await tester.tap(find.text('Set up'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'secret-pass');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(jsonDecode(harness.where('POST', '/auth/2fa/totp/').single.body), {'password': 'secret-pass'});
    expect(find.text('JBSWY3DPEHPK3PXP'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(jsonDecode(harness.where('POST', '/auth/2fa/totp/enable/').single.body), {'code': '123456'});
    expect(find.text('Save your recovery codes'), findsOneWidget);
    expect(find.text('aaaa-1111'), findsOneWidget);
  });

  testWidgets('SecurityScreen links a phone through the Telegram bot flow', (tester) async {
    final harness = ShellHarness((r) {
      switch (r.url.path) {
        case '/auth/phone/':
          return {'masked_phone': '****67', 'expires_in': 300, 'resend_in': 0, 'bot_url': 'https://t.me/bot?start=phone', 'current_methods': <String>[]};
        case '/auth/phone/verify/':
          return accountJson();
      }
      return securityApi(r);
    }, account: accountJson(phoneVerified: false));
    await harness.pump(tester, const SecurityScreen(openPhone: true));

    expect(find.text('Link phone number'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '998901234567');
    await tester.enterText(find.byType(TextField).at(1), 'secret-pass');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    expect(jsonDecode(harness.where('POST', '/auth/phone/').single.body), {'phone': '+998901234567', 'password': 'secret-pass'});
    expect(find.text('Open Telegram bot'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '654321');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(jsonDecode(harness.where('POST', '/auth/phone/verify/').single.body), {'code': '654321'});
    expect(find.text('Phone and Telegram connected.'), findsOneWidget);
  });
}
