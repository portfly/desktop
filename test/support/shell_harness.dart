import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/app/app_settings.dart';
import 'package:portfly_app/app/router.dart';
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/core/theme/app_theme.dart';
import 'package:portfly_app/l10n/l10n.dart';

import 'memory_store.dart';

Map<String, Object?> accountJson({bool phoneVerified = true, Map<String, Object?> extra = const {}}) => {
  'id': 1,
  'username': 'ali',
  'first_name': 'Ali',
  'last_name': 'Karimov',
  'full_name': 'Ali Karimov',
  'photo': null,
  'bio': null,
  'birthday': null,
  'timezone': 'Asia/Tashkent',
  'language': 'en',
  'phone_verified': phoneVerified,
  'phone_masked': '****44',
  'has_telegram': phoneVerified,
  'is_premium': false,
  'is_verified': false,
  'is_hiring': true,
  'premium_until': null,
  'password_changed_at': null,
  'two_factor': {'telegram': phoneVerified, 'totp': false, 'recovery_codes_left': 0},
  'limits': {'daily_ports': 3, 'daily_requests': 10, 'open_requests': 5, 'daily_invites': 20, 'portfolio_max_projects': 6, 'portfolio_max_skills': null},
  ...extra,
};

http.Response jsonReply(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

Map<String, Object?> pageOf(List<Object?> results, {bool more = false}) => {
  'count': results.length,
  'next': more ? 'http://x/next/?page=2' : null,
  'previous': null,
  'results': results,
};

class ShellHarness {
  ShellHarness(this.handler, {Map<String, Object?>? account}) : account = account ?? accountJson();

  final FutureOr<Object?> Function(http.Request request) handler;
  final Map<String, Object?> account;
  final List<http.Request> requests = [];
  late final AppServices services;
  late final GoRouter router;

  Iterable<http.Request> where(String method, String path) => requests.where((r) => r.method == method && r.url.path == path);

  Future<void> pump(WidgetTester tester, Widget screen, {Size size = const Size(420, 900)}) async {
    _start(tester, size);
    Widget stub(String text) => Scaffold(body: Center(child: Text(text)));
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => screen),
        GoRoute(path: '/ports', builder: (_, _) => stub('ports tab')),
        GoRoute(path: '/ports/:uid', builder: (_, state) => stub('port ${state.pathParameters['uid']} tab=${state.uri.queryParameters['tab']}')),
        GoRoute(path: '/messages', builder: (_, state) => stub('messages ${state.uri.queryParameters['port']}')),
        GoRoute(path: '/settings', builder: (_, _) => stub('settings page')),
        GoRoute(path: '/settings/security', builder: (_, _) => stub('security page')),
        GoRoute(path: '/settings/profile', builder: (_, _) => stub('profile page')),
        GoRoute(path: '/settings/storage', builder: (_, _) => stub('storage page')),
      ],
    );
    await _mount(tester);
  }

  Future<void> pumpApp(WidgetTester tester, {required Size size}) async {
    _start(tester, size);
    router = createRouter(services);
    await _mount(tester);
  }

  void _start(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': account};
    final client = MockClient((request) async {
      requests.add(request);
      final body = await handler(request);
      if (body != null) return body is http.Response ? body : jsonReply(body);
      if (request.method == 'GET' && request.url.path == '/auth/me/') return jsonReply(account);
      return jsonReply(pageOf([]));
    });
    services = AppServices.create(storage: store, baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client)..auth.restore();
  }

  Future<void> _mount(WidgetTester tester) async {
    addTearDown(router.dispose);
    await tester.pumpWidget(
      AppServicesScope(
        services: services,
        child: AppSettingsScope(
          settings: services.settings,
          child: MaterialApp.router(
            theme: AppTheme.light(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }
}
