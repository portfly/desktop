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
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/core/theme/app_theme.dart';
import 'package:portfly_app/l10n/l10n.dart';

import 'memory_store.dart';

Map<String, Object?> userJson(int id, String username, String fullName) => {
  'id': id,
  'username': username,
  'full_name': fullName,
  'photo': null,
  'badges': <String>[],
};

Map<String, Object?> portJson({
  int id = 7,
  String uid = 'abcdefghijk',
  String name = 'Mobile redesign',
  String? role = 'owner',
  String status = 'track',
  String? budget = '1500.00',
  String? paid = '0.00',
  bool verified = false,
  bool isAdmin = false,
  bool isHiring = true,
  List<Map<String, Object?>> professions = const [],
  List<Map<String, Object?>> skills = const [],
}) => {
  'id': id,
  'uid': uid,
  'name': name,
  'desc': 'Redesign the app',
  'owner': userJson(1, 'owner_one', 'Owner One'),
  'role': role,
  'membership': null,
  'is_admin': isAdmin,
  'status': status,
  'deadline': '2030-01-15',
  'budget': budget,
  'currency': 'USD',
  'payment_verified': verified,
  if (role == 'owner') 'paid_amount': paid,
  'roles': ['Designer'],
  'professions': professions,
  'skills': skills,
  'is_hiring': isHiring,
  'visibility': 'public',
  'members_count': 1,
  'tasks_count': 4,
  'task_stats': {'todo': 1, 'progress': 1, 'review': 1, 'done': 1, 'backlog': 0, 'effort_total': 8, 'effort_done': 2},
  'team': [
    {'user': userJson(1, 'owner_one', 'Owner One'), 'title': 'Owner', 'role': 'owner'},
    {'user': userJson(2, 'member_two', 'Member Two'), 'title': 'Designer', 'role': 'member'},
  ],
  'created_at': '2030-01-01T10:00:00Z',
  'updated_at': '2030-01-02T10:00:00Z',
};

Map<String, Object?> tagJson(int id, String name) => {'id': id, 'slug': name.toLowerCase(), 'name': name};

Map<String, Object?> page(List<Object?> results, {bool more = false}) => {
  'count': results.length,
  'next': more ? 'http://x/ports/?page=2' : null,
  'previous': null,
  'results': results,
};

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

class PortsHarness {
  PortsHarness(FutureOr<Object?> Function(http.Request request) handler) : requests = [], services = null {
    _handler = handler;
  }

  late final FutureOr<Object?> Function(http.Request request) _handler;
  final List<http.Request> requests;
  AppServices? services;

  http.Client get client => MockClient((request) async {
    requests.add(request);
    final body = await _handler(request);
    return body is http.Response ? body : jsonResponse(body);
  });

  Future<void> pump(WidgetTester tester, Widget screen, {Size size = const Size(900, 1400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    services = AppServices.create(storage: MemoryStore(), baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => screen),
        GoRoute(
          path: '/ports/new',
          builder: (_, _) => const Scaffold(body: Text('new port page')),
        ),
        GoRoute(
          path: '/ports/:uid',
          builder: (_, _) => const Scaffold(body: Text('port page')),
        ),
        GoRoute(
          path: '/messages',
          builder: (_, _) => const Scaffold(body: Text('messages page')),
        ),
      ],
    );
    await tester.pumpWidget(
      AppServicesScope(
        services: services!,
        child: AppSettingsScope(
          settings: services!.settings,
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
}
