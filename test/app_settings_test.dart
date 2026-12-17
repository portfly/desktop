import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/app/app_settings.dart';
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/l10n/l10n.dart';

import 'support/memory_store.dart';

void main() {
  test('every app language is supported by the localizations', () {
    expect(AppSettings.languages.keys.toSet(), AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet());
    expect(AppSettings.languages.length, 10);
  });

  group('first launch', () {
    test('uses a supported device language', () {
      expect(AppSettings.restore(MemoryStore(), deviceLanguage: 'ru').locale, const Locale('ru'));
    });

    test('falls back to English', () {
      expect(AppSettings.restore(MemoryStore(), deviceLanguage: 'pt').locale, const Locale('en'));
    });

    test('a saved language wins over the device', () {
      final store = MemoryStore();
      AppSettings(storage: store).locale = const Locale('ko');
      expect(AppSettings.restore(store, deviceLanguage: 'ru').locale, const Locale('ko'));
    });
  });

  group('account language', () {
    AppServices build(MemoryStore store, Map<String, Object?> me, List<String> patched) => AppServices.create(
      storage: store,
      baseUrl: 'http://x',
      window: NoopWindowMode(),
      deviceLanguage: 'en',
      httpClient: MockClient((r) async {
        if (r.method == 'PATCH') patched.add(r.body);
        return http.Response.bytes('{"id":1,"username":"ali","language":"${me['language']}"}'.codeUnits, 200, headers: {'content-type': 'application/json'});
      }),
    );

    test('login applies the account language', () async {
      final services = build(MemoryStore(), {'language': 'tr'}, []);
      await services.auth.signup(username: 'ali', firstName: 'A', lastName: 'B', password: 'p', language: 'en');
      expect(services.settings.locale, const Locale('tr'));
    });

    test('a language picked before login is saved to the account', () async {
      final patched = <String>[];
      final services = build(MemoryStore(), {'language': 'en'}, patched);
      services.settings.locale = const Locale('de');
      await services.auth.signup(username: 'ali', firstName: 'A', lastName: 'B', password: 'p', language: 'de');
      expect(patched.single, contains('"language":"de"'));
      expect(services.settings.localeChosen, false);
      expect(services.settings.locale, const Locale('de'));
    });
  });
}
