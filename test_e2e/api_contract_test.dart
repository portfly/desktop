@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:portfly/app/app_services.dart';
import 'package:portfly/core/config/app_config.dart';
import 'package:portfly/core/network/api_client.dart';
import 'package:portfly/core/network/api_exception.dart';
import 'package:portfly/core/network/json.dart';
import 'package:portfly/features/auth/application/auth_controller.dart';
import 'package:portfly/features/auth/data/auth_api.dart';
import 'package:portfly/features/messages/data/message_models.dart';
import 'package:portfly/features/messages/data/messages_api.dart';
import 'package:portfly/features/messages/presentation/chat_format.dart';
import 'package:portfly/features/notifications/application/notification_routes.dart';
import 'package:portfly/features/notifications/data/notifications_api.dart';
import 'package:portfly/features/ports/data/document_download.dart';
import 'package:portfly/features/ports/data/port_models.dart';
import 'package:portfly/features/ports/data/ports_api.dart';
import 'package:portfly/features/settings/data/plan_rows.dart';
import 'package:portfly/features/settings/data/settings_api.dart';
import 'package:portfly/features/settings/data/settings_models.dart';
import 'package:portfly/features/tasks/data/task_models.dart';
import 'package:portfly/features/tasks/data/tasks_api.dart';

import '../test/support/memory_store.dart';

const productionApi = 'https://api.portfly.me';
const password = 'Vivid-Harbor-Lantern-42!';
const onePixelPng = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

const urlsWithoutScreen = {'/earnings', '/explore', '/portfolio/reviews'};

final jwt = RegExp(r'^[\w-]+\.[\w-]+\.[\w-]+$');
final cyrillic = RegExp(r'[А-Яа-яЁё]');
final itemKey = RegExp(r'^[A-Z0-9]{3}$');

final serverKeys = <String>{};
final authCalls = <DateTime>[];
final sentHeaders = <String>{};

void collectKeys(Object? value) {
  if (value is Map) {
    for (final e in value.entries) {
      serverKeys.add('${e.key}');
      collectKeys(e.value);
    }
  } else if (value is List) {
    value.forEach(collectKeys);
  }
}

class RecordingClient extends http.BaseClient {
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    sentHeaders.addAll(request.headers.keys.map((h) => h.toLowerCase()));
    if (request.url.path.startsWith('/auth/') && request.method != 'GET') authCalls.add(DateTime.now());
    final res = await _inner.send(request);
    final bytes = await res.stream.toBytes();
    if ((res.headers['content-type'] ?? '').contains('json')) collectKeys(jsonDecode(utf8.decode(bytes)));
    return http.StreamedResponse(http.ByteStream.fromBytes(bytes), res.statusCode, headers: res.headers, request: res.request, reasonPhrase: res.reasonPhrase);
  }

  @override
  void close() => _inner.close();
}

class Actor {
  Actor(this.username, this.language) : services = AppServices.create(storage: MemoryStore(), deviceLanguage: language, httpClient: RecordingClient());

  final String username;
  final String language;
  final AppServices services;

  AuthController get auth => services.auth;
  ApiClient get client => services.api;
  int get id => auth.account!.id;
  String? get token => auth.accessToken;
  AuthApi get authApi => AuthApi(client);
  PortsApi get ports => PortsApi(client);
  TasksApi get tasks => TasksApi(client);
  MessagesApi get messages => MessagesApi(client);
  NotificationsApi get notifications => NotificationsApi(client);
  SettingsApi get settings => SettingsApi(client);
}

Future<String> sql(String statement) async {
  final res = await Process.run('docker', ['exec', 'portfly_db', 'psql', '-U', 'portfly', '-d', 'test_portfly', '-Atc', statement]);
  expect(res.exitCode, 0, reason: '${res.stderr}');
  return '${res.stdout}'.trim();
}

Future<String> totpCode(String secret, {int ahead = 0}) async {
  const script = '''
import base64, hashlib, hmac, struct, sys, time
key = base64.b32decode(sys.argv[1] + '=' * (-len(sys.argv[1]) % 8))
digest = hmac.new(key, struct.pack('>Q', int(time.time()) // 30 + int(sys.argv[2])), hashlib.sha1).digest()
offset = digest[-1] & 15
print(str((struct.unpack('>I', digest[offset:offset + 4])[0] & 0x7fffffff) % 1000000).zfill(6))
''';
  final res = await Process.run('python3', ['-c', script, secret, '$ahead']);
  expect(res.exitCode, 0, reason: '${res.stderr}');
  return '${res.stdout}'.trim();
}

Future<void> withoutPhone(Actor actor, Future<void> Function() body) async {
  await sql("update users_user set phone_verified=false where username='${actor.username}'");
  try {
    await body();
  } finally {
    await sql("update users_user set phone_verified=true where username='${actor.username}'");
  }
}

Future<void> authQuiet() async {
  final last = authCalls.isEmpty ? null : authCalls.last;
  if (last == null) return;
  final wait = last.add(const Duration(seconds: 61)).difference(DateTime.now());
  if (!wait.isNegative) await Future<void>.delayed(wait);
}

Future<ApiException> failure(Future<Object?> call) async {
  try {
    await call;
  } on ApiException catch (e) {
    return e;
  }
  fail('Expected an API error');
}

Future<http.Response> fetch(String url, {String? token, Map<String, String> headers = const {}}) =>
    http.get(Uri.parse(url), headers: {'Authorization': ?(token == null ? null : 'Bearer $token'), ...headers});

/// Media manzili sayt domenida (`SITE_URL/media/...`), sayt uni API'dan proksilaydi: fayl API xostida ham borligi tekshiriladi.
Future<void> expectMediaFile(String? url) async {
  expect(url, isNotNull);
  final uri = Uri.parse(url!);
  expect(uri.isAbsolute, isTrue, reason: url);
  expect(uri.path, startsWith('/media/'), reason: url);
  final res = await fetch('${AppConfig.apiUrl}${uri.path}');
  expect(res.statusCode, 200, reason: url);
  expect(res.bodyBytes, isNotEmpty);
}

/// Haqiqiy backend bilan ikki foydalanuvchili sayohat; faqat `test_portfly` bazasiga yozadi (telefon, to'lov, ma'lumotnoma).
/// `testserver` Redis'ni dev muhit bilan bo'lishadi: huey'ni `immediate` qiluvchi alohida sozlama bilan ishga tushiring.
/// `flutter test --no-pub test_e2e --dart-define=API_URL=http://<ip>:8099`. Auth limiti 20/min: auth'ga ko'p murojaat qiladigan testlar oldin authQuiet() bilan oynani bo'shatadi.
void main() {
  final run = DateTime.now().millisecondsSinceEpoch.toRadixString(36).replaceAll(RegExp(r'[0-9]'), 'x').substring(2);
  final a = Actor('e2ea$run', 'ru');
  final b = Actor('e2eb$run', 'uz');
  late Directory temp;
  late String pngPath;
  late String photoPath;
  late Port port;
  late Port freePort;
  late Port thirdPort;
  late PortMember applicant;
  late TaskItem task;
  late PortDocument document;
  late Message mention;

  group('Portfly API contract', skip: AppConfig.apiUrl == productionApi ? 'Run with --dart-define=API_URL=<test server>' : false, () {
    setUpAll(() async {
      temp = await Directory.systemTemp.createTemp('portfly_e2e_');
      pngPath = '${temp.path}/pixel.png';
      File(pngPath).writeAsBytesSync(base64Decode(onePixelPng));
      photoPath = File('assets/icon/icon.png').copySync('${temp.path}/photo.png').path;
    });

    tearDownAll(() async {
      a.services.api.close();
      b.services.api.close();
      await temp.delete(recursive: true);
    });

    test('signup returns tokens in the body and honours the language', () async {
      await a.auth.signup(username: a.username, firstName: 'Anna', lastName: 'Petrova', password: password, language: 'ru');
      await b.auth.signup(username: b.username, firstName: 'Bobur', lastName: 'Karimov', password: password, language: 'uz');
      for (final actor in [a, b]) {
        expect(actor.auth.isSignedIn, isTrue);
        expect(actor.auth.accessToken, matches(jwt));
        expect(actor.auth.refreshToken, matches(jwt));
        expect(actor.services.settings.locale.languageCode, actor.language);
      }
    });

    test('/auth/me/ fills the account model', () async {
      final me = await a.authApi.me();
      expect(me.id, greaterThan(0));
      expect(me.username, a.username);
      expect(me.firstName, 'Anna');
      expect(me.lastName, 'Petrova');
      expect(me.fullName, 'Anna Petrova');
      expect(me.displayName, 'Anna Petrova');
      expect(me.language, 'ru');
      expect(me.phoneVerified, isFalse);
      expect(me.photo, isNull);
      expect(me.isPremium, isFalse);
      expect(me.isVerified, isFalse);
      expect(me.hasTelegram, isFalse);
      expect(me.json.object('two_factor'), isNotNull);
      expect(me.json.object('two_factor')!.flag('totp'), isFalse);
      expect(me.json.object('limits'), isNotEmpty);
      expect(me.json.date('date_joined'), isNotNull);
      expect(me.json['is_hiring'], isA<bool>());
    });

    test('private work needs no phone, making a port public does', () async {
      final private = await b.ports.create(name: 'Private draft $run', desc: '', visibility: 'private');
      await b.tasks.create(TaskDraft(portId: private.id, title: 'Draft', desc: '', type: TaskType.task, priority: TaskPriority.low, level: TaskLevel.easy, assigneeIds: const [], backlog: false));
      expect((await failure(b.ports.update(private.uid, {'visibility': 'public'}))).code, 'phone_required');
      await b.ports.delete(private.uid);

      final error = await failure(a.ports.create(name: 'Blocked', desc: '', visibility: 'public'));
      expect(error.status, 403);
      expect(error.code, 'phone_required');
      expect(error.message, matches(cyrillic));
    });

    test('verified phone reaches the account', () async {
      final suffix = DateTime.now().millisecondsSinceEpoch % 1000000;
      await sql("update users_user set phone_verified=true, phone=${998900000000 + suffix} where username='${a.username}'");
      await sql("update users_user set phone_verified=true, phone=${998910000000 + suffix} where username='${b.username}'");
      for (final actor in [a, b]) {
        await actor.auth.reload();
        expect(actor.auth.account!.phoneVerified, isTrue);
        expect(actor.auth.account!.json.string('phone_masked'), contains('*'));
      }
    });

    test('a saved IANA timezone survives the next login', () async {
      await a.settings.updateProfile({'timezone': 'Asia/Tashkent'});
      final device = Actor(a.username, 'ru');
      final flow = await device.authApi.startLogin(a.username);
      await device.auth.password(flow, password);
      expect(device.auth.account!.json.string('timezone'), 'Asia/Tashkent');
      await device.auth.logout();
    });

    test('login with username and password', () async {
      final device = Actor(a.username, 'ru');
      final flow = await device.authApi.startLogin(a.username);
      expect(flow, isNotEmpty);
      final step = await device.auth.password(flow, password);
      expect(step.done, isTrue);
      expect(device.auth.accessToken, matches(jwt));
      expect(device.auth.refreshToken, matches(jwt));
      expect(device.auth.account!.username, a.username);
      expect(device.auth.account!.language, 'ru');
    });

    test('expired access token is refreshed by the client', () async {
      final device = Actor(a.username, 'ru');
      await device.auth.password(await device.authApi.startLogin(a.username), password);
      await device.auth.saveTokens(access: 'broken.access.token');
      final me = await device.authApi.me();
      expect(me.id, a.id);
      expect(device.auth.accessToken, matches(jwt));
      expect(device.auth.accessToken, isNot('broken.access.token'));
      expect(device.auth.isSignedIn, isTrue);
    });

    test('dead session signs the client out', () async {
      final device = Actor(a.username, 'ru');
      await device.auth.password(await device.authApi.startLogin(a.username), password);
      await device.auth.saveTokens(access: 'broken.access.token', refresh: 'broken.refresh.token');
      final error = await failure(device.authApi.me());
      expect(error.status, 401);
      expect(device.auth.isSignedIn, isFalse);
    });

    test('PATCH language', () async {
      expect(await a.auth.saveLanguage('de'), isTrue);
      expect((await a.authApi.me()).language, 'de');
      expect(await a.auth.saveLanguage('zh'), isTrue);
      expect((await a.authApi.me()).language, 'zh');
      expect(await a.auth.saveLanguage('ru'), isTrue);
      expect((await a.authApi.me()).language, 'ru');
    });

    test('server error text arrives in the account language', () async {
      a.client.language = () => 'en';
      try {
        final error = await failure(a.ports.create(name: 'Cheap', desc: '', visibility: 'public', budget: '1'));
        expect(error.status, 400);
        expect(error.code, 'validation');
        expect(error.fields['budget'], matches(cyrillic));
        expect(error.message, matches(cyrillic));
      } finally {
        a.client.language = () => a.services.settings.locale.languageCode;
      }
    });

    test('guest error text follows Accept-Language', () async {
      final guest = Actor('guest$run', 'ru');
      final flow = await guest.authApi.startLogin('nobody$run');
      final error = await failure(guest.authApi.password(flow, 'wrong-password'));
      expect(error.code, 'wrong_password');
      expect(error.message, matches(cyrillic));
    });

    test('create, update and read a paid public port', () async {
      port = await a.ports.create(name: 'Contract Port $run', desc: 'Port for the contract test', visibility: 'public', budget: '500', deadline: '2027-06-30');
      expect(port.id, greaterThan(0));
      expect(port.uid, hasLength(11));
      expect(port.name, 'Contract Port $run');
      expect(port.desc, 'Port for the contract test');
      expect(port.owner!.id, a.id);
      expect(port.owner!.username, a.username);
      expect(port.owner!.fullName, 'Anna Petrova');
      expect(port.role, 'owner');
      expect(port.isOwner, isTrue);
      expect(port.isTeam, isTrue);
      expect(port.canManage, isTrue);
      expect(port.isAdmin, isFalse);
      expect(port.status, 'track');
      expect(port.isClosed, isFalse);
      expect(port.deadline, '2027-06-30');
      expect(port.deadlineDate, DateTime(2027, 6, 30));
      expect(port.budget, '500.00');
      expect(port.isPaid, isTrue);
      expect(port.currency, 'USD');
      expect(port.paymentVerified, isFalse);
      expect(port.paidAmount, '0.00');
      expect(port.visibility, 'public');
      expect(port.team.single.role, 'owner');
      expect(port.team.single.title, isNotEmpty);
      expect(port.team.single.user.id, a.id);
      expect(port.createdAt, isNotNull);
      expect(port.updatedAt, isNotNull);

      port = await a.ports.update(port.uid, {
        'name': port.name,
        'deadline': null,
        'desc': port.desc,
        'status': 'risk',
        'budget': '600',
        'roles': ['Developer', 'Designer'],
        'visibility': 'link',
      });
      expect(port.deadline, isNull);
      expect(port.status, 'risk');
      expect(port.budget, '600.00');
      expect(port.visibility, 'link');
      expect(port.roles, ['Developer', 'Designer']);

      port = await a.ports.update(port.uid, {'status': 'track', 'budget': '500', 'deadline': '2027-06-30', 'visibility': 'public', 'is_hiring': true});
      expect(port.isHiring, isTrue);
      expect(port.deadline, '2027-06-30');
    });

    test('list ports and port detail', () async {
      final page = await a.ports.list();
      expect(page.count, greaterThanOrEqualTo(1));
      expect(page.items.map((p) => p.uid), contains(port.uid));
      expect((await a.ports.list(status: 'track', search: port.name)).items.single.uid, port.uid);
      expect((await a.ports.list(status: 'risk', search: port.name)).items, isEmpty);
      final detail = await a.ports.get(port.uid);
      expect(detail.id, port.id);
      expect(detail.membersCount, 0);
      expect(detail.tasksCount, 0);
      expect(detail.stats.json.keys, containsAll(['todo', 'progress', 'review', 'done', 'backlog', 'effort_total', 'effort_done']));

      final refs = await a.tasks.teamPorts();
      final ref = refs.firstWhere((r) => r.uid == port.uid);
      expect(ref.id, port.id);
      expect(ref.name, port.name);
      expect(ref.desc, port.desc);
      expect(ref.status, 'track');
      expect(ref.role, 'owner');
      expect(ref.manage, isTrue);
      expect(ref.isMember, isTrue);
      expect(ref.deadline, '2027-06-30');
      expect(ref.owner!.id, a.id);
      expect(ref.team.single.isOwner, isTrue);
      expect((await a.tasks.port(port.uid)).uid, port.uid);
    });

    test('visitor view of a port hides owner money', () async {
      final seen = await b.ports.get(port.uid);
      expect(seen.role, isNull);
      expect(seen.isVisitor, isTrue);
      expect(seen.membership, isNull);
      expect(seen.paidAmount, isNull);
      expect(seen.budget, '500.00');
      expect(seen.owner!.id, a.id);
      expect(seen.uid, port.uid);
      expect(seen.name, port.name);
      expect(seen.desc, port.desc);
      expect(seen.owner!.name, 'Anna Petrova');
      expect(seen.roles, ['Developer', 'Designer']);
      expect(seen.isHiring, isTrue);
      expect(seen.paymentVerified, isFalse);
      expect(seen.currency, 'USD');
      expect(seen.membersCount, 0);
      expect(seen.deadlineDate, DateTime(2027, 6, 30));
      expect(seen.createdAt, isNotNull);
    });

    test('join request reaches the owner', () async {
      await b.ports.join(port.uid, role: 'Developer', note: 'Ready to start', bid: '300', days: 10);
      final mine = await b.ports.members(port.id);
      expect(mine.single.user.id, b.id);
      expect(mine.single.status, 'request');

      final requests = await a.ports.members(port.id, status: 'request');
      applicant = requests.single;
      expect(applicant.id, greaterThan(0));
      expect(applicant.portId, port.id);
      expect(applicant.portUid, port.uid);
      expect(applicant.portName, port.name);
      expect(applicant.user.id, b.id);
      expect(applicant.user.username, b.username);
      expect(applicant.user.fullName, 'Bobur Karimov');
      expect(applicant.user.name, 'Bobur Karimov');
      expect(applicant.title, 'Developer');
      expect(applicant.note, 'Ready to start');
      expect(applicant.currency, 'USD');
      expect(applicant.bid, '300.00');
      expect(applicant.days, 10);
      expect(applicant.amount, isNull);
      expect(applicant.offer, isNull);
      expect(applicant.isAdmin, isFalse);
      expect(applicant.createdAt, isNotNull);

      final seen = await b.ports.get(port.uid);
      expect(seen.role, 'request');
      expect(seen.membership, applicant.id);

      final card = (await a.ports.list()).items.firstWhere((p) => p.uid == port.uid);
      expect(card.id, port.id);
      expect(card.name, port.name);
      expect(card.status, 'track');
      expect(card.role, 'owner');
      expect(card.budget, '500.00');
      expect(card.isPaid, isTrue);
      expect(card.isClosed, isFalse);
      expect(card.owner!.name, 'Anna Petrova');
    });

    test('payment makes the port verified', () async {
      await a.ports.startPayment(port.id);
      final pending = (await a.ports.payments(port.id)).single;
      expect(pending.id, greaterThan(0));
      expect(pending.amount, '500.00');
      expect(pending.currency, 'USD');
      expect(pending.status, 'pending');
      expect(pending.paidAt, isNull);
      expect(pending.createdAt, isNotNull);

      await sql("update ports_payments set status='paid', paid_at=now(), provider='test', transaction_id='e2e-$run' where id=${pending.id}");

      final paid = (await a.ports.payments(port.id)).single;
      expect(paid.status, 'paid');
      expect(paid.paidAt, isNotNull);
      final fresh = await a.ports.get(port.uid);
      expect(fresh.paymentVerified, isTrue);
      expect(fresh.paidAmount, '500.00');
    });

    test('hiring and offers', () async {
      await a.ports.setStatus(applicant.id, 'candidate');

      final owner = await a.ports.hiring(applicant.id);
      expect(owner.side, 'owner');
      expect(owner.isOwnerSide, isTrue);
      expect(owner.isOpen, isTrue);
      expect(owner.available, '500.00');
      expect(owner.portUid, port.uid);
      expect(owner.portName, port.name);
      expect(owner.budget, '500.00');
      expect(owner.currency, 'USD');
      expect(owner.paymentVerified, isTrue);
      expect(owner.owner!.id, a.id);
      expect(owner.member.id, applicant.id);
      expect(owner.member.status, 'candidate');
      expect(owner.member.bid, '300.00');

      final candidate = await b.ports.hiring(applicant.id);
      expect(candidate.side, 'candidate');
      expect(candidate.available, isNull);

      await withoutPhone(a, () async {
        expect((await failure(a.ports.sendOffer(applicant.id, amount: '100', note: 'No phone'))).code, 'phone_required');
      });
      await a.ports.sendOffer(applicant.id, amount: '100', note: 'First offer');
      expect((await b.ports.hiring(applicant.id)).member.offer!.amount, '100.00');
      await a.ports.withdrawOffer(applicant.id);
      await a.ports.sendOffer(applicant.id, amount: '200', note: 'Second offer');
      await b.ports.answerOffer(applicant.id, false);
      await a.ports.sendOffer(applicant.id, amount: '300', note: 'Final offer');
      final pending = (await b.ports.hiring(applicant.id)).member.offer!;
      expect(pending.id, greaterThan(0));
      expect(pending.amount, '300.00');
      expect(pending.note, 'Final offer');
      await b.ports.answerOffer(applicant.id, true);

      final history = await b.ports.offers(applicant.id);
      expect(history.map((o) => o.status), ['accepted', 'declined', 'withdrawn']);
      expect(history.first.id, greaterThan(0));
      expect(history.first.amount, '300.00');
      expect(history.first.note, 'Final offer');
      expect(history.first.respondedAt, isNotNull);
      expect(history.first.createdAt, isNotNull);

      expect((await b.ports.get(port.uid)).role, 'accepted');
      expect((await b.ports.get(port.uid)).isTeam, isTrue);
    });

    test('members', () async {
      final members = await a.ports.members(port.id);
      final member = members.firstWhere((m) => m.id == applicant.id);
      expect(member.status, 'accepted');
      expect(member.amount, '300.00');
      expect(member.title, 'Developer');
      expect(member.offer, isNull);

      await a.ports.setAdmin(member.id, true);
      expect((await b.ports.get(port.uid)).isAdmin, isTrue);
      expect((await b.ports.get(port.uid)).canManage, isTrue);
      await a.ports.setAdmin(member.id, false);
      expect((await b.ports.get(port.uid)).isAdmin, isFalse);

      final team = (await a.ports.get(port.uid)).team;
      expect(team, hasLength(2));
      final entry = team.firstWhere((t) => t.user.id == b.id);
      expect(entry.role, 'member');
      expect(entry.title, 'Developer');
      expect((await a.tasks.port(port.uid)).member(b.id)!.role, 'member');
    });

    test('invitation to a private port stays anonymous, like the site', () async {
      freePort = await a.ports.create(name: 'Private Port $run', desc: '', visibility: 'private');
      expect(freePort.budget, isNull);
      expect(freePort.isPaid, isFalse);
      expect(freePort.deadline, isNull);
      await a.ports.invite(portId: freePort.id, username: b.username, title: 'Reviewer');

      final invitation = (await b.ports.members(freePort.id, status: 'invited')).single;
      expect(invitation.portUid, freePort.uid);
      expect(invitation.title, 'Reviewer');
      expect(invitation.user.id, b.id);
      expect((await failure(b.ports.get(freePort.uid))).status, 404);
    });

    test('invitation to a link port names the port and the owner', () async {
      await a.ports.update(freePort.uid, {'visibility': 'link'});
      final invitation = (await b.ports.members(freePort.id, status: 'invited')).single;
      final seen = await b.ports.get(freePort.uid);
      expect(seen.name, freePort.name);
      expect(seen.owner!.name, 'Anna Petrova');
      expect(seen.owner!.username, a.username);
      expect(seen.role, 'invited');

      await b.ports.answerInvitation(invitation.id, true);
      expect((await b.ports.get(freePort.uid)).role, 'accepted');
      await a.ports.removeMember(invitation.id);
      expect(await a.ports.members(freePort.id), isEmpty);
    });

    test('invited role reaches the port and the invitation can be declined', () async {
      thirdPort = await a.ports.create(name: 'Open Port $run', desc: 'Open to everyone', visibility: 'public');
      await a.ports.update(thirdPort.uid, {'is_hiring': true});
      await a.ports.invite(portId: thirdPort.id, username: b.username, title: 'Tester');

      expect((await b.ports.get(thirdPort.uid)).role, 'invited');

      final invitation = (await b.ports.members(thirdPort.id, status: 'invited')).single;
      await b.ports.answerInvitation(invitation.id, false);
      expect(await b.ports.members(thirdPort.id, status: 'invited'), isEmpty);
    });

    test('plain join request can be rejected', () async {
      await b.ports.join(thirdPort.uid, note: 'Let me in');
      a.client.language = () => 'en';
      try {
        final joined = (await a.notifications.page()).items.firstWhere((n) => n.url == '/ports/${thirdPort.uid}/hiring');
        expect(joined.kind, 'join_request');
        expect(joined.title, matches(cyrillic));
        expect(joined.title, 'Bobur Karimov хочет вступить в порт ${thirdPort.name}');
      } finally {
        a.client.language = () => a.services.settings.locale.languageCode;
      }
      final request = (await a.ports.members(thirdPort.id, status: 'request')).single;
      expect(request.title, isEmpty);
      expect(request.note, 'Let me in');
      await a.ports.setStatus(request.id, 'rejected');
      expect((await b.ports.get(thirdPort.uid)).role, 'rejected');
      expect((await failure(b.ports.join(thirdPort.uid, note: 'Again'))).message, isNotEmpty);
      await a.ports.delete(thirdPort.uid);
      expect((await failure(a.ports.get(thirdPort.uid))).status, 404);
    });

    test('create, update and move a task', () async {
      await withoutPhone(a, () async {
        final draft = TaskDraft(portId: port.id, title: 't', desc: '', type: TaskType.task, priority: TaskPriority.low, level: TaskLevel.easy, assigneeIds: const [], backlog: false);
        expect((await failure(a.tasks.create(draft))).code, 'phone_required');
      });
      task = await a.tasks.create(
        TaskDraft(
          portId: port.id,
          title: 'Wire the contract',
          desc: 'Real server, real fields',
          type: TaskType.bug,
          priority: TaskPriority.high,
          level: TaskLevel.hard,
          assigneeIds: [a.id, b.id],
          backlog: false,
        ),
      );
      expect(task.id, greaterThan(0));
      expect(task.portId, port.id);
      expect(task.portUid, port.uid);
      expect(task.key, matches(itemKey));
      expect(task.title, 'Wire the contract');
      expect(task.desc, 'Real server, real fields');
      expect(task.type, TaskType.bug);
      expect(task.priority, TaskPriority.high);
      expect(task.level, TaskLevel.hard);
      expect(task.group, TaskGroup.todo);
      expect(task.backlog, isFalse);
      expect(task.assignees.map((u) => u.id), unorderedEquals([a.id, b.id]));
      expect(task.assignees.firstWhere((u) => u.id == b.id).fullName, 'Bobur Karimov');
      expect(task.timeSpent, 0);
      expect(task.timerStartedAt, isNull);
      expect(task.updatedAt, isNotNull);

      final updated = await a.tasks.update(task.id, {'title': 'Wire the real contract', 'priority': 'low', 'level': 'easy', 'type': 'story', 'order': 7});
      expect(updated.title, 'Wire the real contract');
      expect(updated.priority, TaskPriority.low);
      expect(updated.level, TaskLevel.easy);
      expect(updated.type, TaskType.story);
      expect(updated.order, 7);

      final edited = await a.tasks.update(
        task.id,
        TaskDraft(
          portId: port.id,
          title: updated.title,
          desc: 'Edited in the task editor',
          type: TaskType.story,
          priority: TaskPriority.low,
          level: TaskLevel.easy,
          assigneeIds: [a.id, b.id],
          backlog: false,
        ).body,
      );
      expect(edited.desc, 'Edited in the task editor');

      final moved = await b.tasks.move(task.id, TaskGroup.review);
      expect(moved.group, TaskGroup.review);
      expect((await a.tasks.move(task.id, TaskGroup.todo)).group, TaskGroup.todo);

      expect((await a.tasks.setBacklog(task.id, true)).backlog, isTrue);
      expect((await a.tasks.setBacklog(task.id, false)).backlog, isFalse);

      final extra = await a.tasks.create(
        TaskDraft(
          portId: port.id,
          title: 'Backlog idea',
          desc: '',
          type: TaskType.task,
          priority: TaskPriority.medium,
          level: TaskLevel.normal,
          assigneeIds: const [],
          backlog: true,
        ),
      );
      expect(extra.backlog, isTrue);
      expect((await a.tasks.tasks(port: port.id)).map((t) => t.id), containsAll([task.id, extra.id]));
      expect((await a.tasks.tasks(port: port.id, status: 'backlog')).single.id, extra.id);
      expect((await a.tasks.task(task.id)).key, task.key);
      expect((await b.tasks.tasks(port: port.id)).single.id, task.id);
      await a.tasks.delete(extra.id);

      task = await a.tasks.task(task.id);
      final briefs = await a.ports.tasks(port.id);
      expect(briefs.single.type, 'story');
      expect(briefs.single.group, 'todo');
      expect(briefs.single.level, 'easy');
      expect(briefs.single.weight, 1);
      expect(briefs.single.assigneeIds, unorderedEquals([a.id, b.id]));

      expect((await b.tasks.tasks(port: port.id)).where((t) => !t.done), hasLength(1));
      final soon = await a.tasks.update(task.id, {'order': 8});
      final due = (await b.tasks.tasks(port: port.id)).single;
      expect(due.id, task.id);
      expect(due.portId, port.id);
      expect(due.portUid, port.uid);
      expect(due.key, task.key);
      expect(due.title, task.title);
      expect(due.updatedAt, isNotNull);
      task = soon;

      final stats = (await a.ports.get(port.uid)).stats;
      expect(stats.todo, 1);
      expect(stats.open, 1);
      expect(stats.effortTotal, greaterThan(0));
    });

    test('board write: group and order persist and the list comes back sorted', () async {
      TaskDraft draft(String title, List<int> who) => TaskDraft(
        portId: port.id,
        title: title,
        desc: '',
        type: TaskType.task,
        priority: TaskPriority.medium,
        level: TaskLevel.normal,
        assigneeIds: who,
        backlog: false,
      );
      final shared = await a.tasks.create(draft('Board shared', [a.id, b.id]));
      final managers = await a.tasks.create(draft('Board manager', [a.id]));
      final assignees = await a.tasks.create(draft('Board assignee', [b.id]));

      final placed = await a.tasks.update(shared.id, {'group': 'progress', 'order': 300});
      expect(placed.group, TaskGroup.progress);
      expect(placed.order, 300);
      await a.tasks.update(managers.id, {'group': 'progress', 'order': 100});

      final own = await b.tasks.update(assignees.id, {'group': 'progress', 'order': 200});
      expect(own.group, TaskGroup.progress);
      expect(own.order, 200);
      final reordered = await b.tasks.update(assignees.id, {'order': 250});
      expect(reordered.order, 250);

      expect((await a.tasks.task(shared.id)).order, 300);
      expect((await a.tasks.task(managers.id)).group, TaskGroup.progress);
      expect((await a.tasks.task(managers.id)).order, 100);
      final reread = await b.tasks.task(assignees.id);
      expect(reread.group, TaskGroup.progress);
      expect(reread.order, 250);

      final seenByManager = [for (final t in await a.tasks.tasks(port: port.id)) if (t.group == TaskGroup.progress) t];
      expect(seenByManager.map((t) => t.id), [managers.id, assignees.id, shared.id]);
      expect(seenByManager.map((t) => t.order), [100, 250, 300]);
      final all = await a.tasks.tasks(port: port.id);
      expect(all.map((t) => t.order), orderedEquals([...all.map((t) => t.order)]..sort()));
      final seenByAssignee = [for (final t in await b.tasks.tasks(port: port.id)) if (t.group == TaskGroup.progress) t];
      expect(seenByAssignee.map((t) => t.id), [assignees.id, shared.id]);

      await expectLater(b.tasks.update(assignees.id, {'title': 'Renamed', 'order': 1}), throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)));

      for (final t in [shared, managers, assignees]) {
        await a.tasks.delete(t.id);
      }
    });

    test('timers', () async {
      final started = await b.tasks.startTimer(task.id);
      expect(started.running, isTrue);
      expect(started.timerStartedAt, isNotNull);
      expect(started.group, TaskGroup.progress);

      await Future<void>.delayed(const Duration(milliseconds: 1200));

      final summaryWhileRunning = await a.tasks.timerSummary(portId: port.id, since: DateTime.now().subtract(const Duration(hours: 1)));
      final running = summaryWhileRunning.running.single;
      expect(running.isRunning, isTrue);
      expect(running.endedAt, isNull);
      expect(running.user.id, b.id);
      expect(running.taskId, task.id);
      expect(running.taskKey, task.key);
      expect(running.taskTitle, task.title);

      final paused = await b.tasks.pauseTimer(task.id);
      expect(paused.running, isFalse);
      expect(paused.timeSpent, greaterThan(0));

      final entries = await a.tasks.taskTimers(task.id);
      expect(entries.single.id, greaterThan(0));
      expect(entries.single.taskId, task.id);
      expect(entries.single.user.username, b.username);
      expect(entries.single.seconds, greaterThan(0));
      expect(entries.single.endedAt, isNotNull);
      expect(entries.single.isRunning, isFalse);

      final summary = await a.tasks.timerSummary(portId: port.id, userId: b.id, since: DateTime.now().subtract(const Duration(hours: 1)));
      expect(summary.total, greaterThan(0));
      expect(summary.running, isEmpty);
      expect(summary.users.single.user.id, b.id);
      expect(summary.users.single.seconds, greaterThan(0));
      expect(summary.users.single.entries, 1);
      expect(summary.users.single.running, isFalse);
      expect(summary.tasks.single.id, task.id);
      expect(summary.tasks.single.key, task.key);
      expect(summary.tasks.single.title, task.title);
      expect(summary.tasks.single.group, TaskGroup.progress);
      expect(summary.tasks.single.seconds, greaterThan(0));

      final log = await a.tasks.timerEntries(portId: port.id);
      expect(log.items.single.taskKey, task.key);
      expect(log.items.single.user.id, b.id);
      expect(log.hasMore, isFalse);
    });

    test('documents upload and real download', () async {
      final bytes = utf8.encode('%PDF-1.4\ncontract\n%%EOF\n');
      final file = File('${temp.path}/brief.pdf')..writeAsBytesSync(bytes);
      document = await a.ports.upload(port.id, file.path);
      expect(document.id, greaterThan(0));
      expect(document.key, matches(itemKey));
      expect(document.name, 'brief.pdf');
      expect(document.kind, 'pdf');
      expect(document.size, bytes.length);
      expect(document.extension, 'pdf');
      expect(document.url, startsWith('/ports/documents/'));
      expect(document.user!.id, a.id);
      expect(document.createdAt, isNotNull);

      final listed = (await b.ports.documents(port.id)).single;
      expect(listed.id, document.id);
      expect(listed.url, document.url);

      final path = await downloadDocument(api: b.client, url: document.url, name: document.name);
      expect(File(path).readAsBytesSync(), bytes);
      await File(path).parent.delete(recursive: true);

      final inline = await downloadDocument(api: b.client, url: '${document.url}?inline=1', name: document.name);
      expect(File(inline).readAsBytesSync(), bytes);
      await File(inline).parent.delete(recursive: true);

      await b.auth.saveTokens(access: 'broken.access.token');
      final refreshed = await downloadDocument(api: b.client, url: document.url, name: document.name);
      expect(File(refreshed).readAsBytesSync(), bytes);
      await File(refreshed).parent.delete(recursive: true);
      expect(b.token, matches(jwt));

      expect((await fetch('${AppConfig.apiUrl}${document.url}')).statusCode, 401);

      final picture = await a.ports.upload(port.id, pngPath);
      expect(picture.kind, 'image');
      await a.ports.deleteDocument(picture.id);
    });

    test('messages, mentions, unread and images', () async {
      mention = await a.messages.send(port.id, 'Hi @${b.username}, see #${task.key} and #${document.key}');
      expect(mention.id, greaterThan(0));
      expect(mention.portId, port.id);
      expect(mention.kind, MessageKind.message);
      expect(mention.isEvent, isFalse);
      expect(mention.user!.id, a.id);
      expect(mention.isMine(a.id), isTrue);
      expect(mention.imageUrl, isNull);
      expect(mention.users.single.id, b.id);
      expect(mention.users.single.username, b.username);
      expect(mention.tasks.single.id, task.id);
      expect(mention.tasks.single.key, task.key);
      expect(mention.tasks.single.title, task.title);
      expect(mention.tasks.single.group, TaskGroup.progress);
      expect(mention.documents.single.id, document.id);
      expect(mention.documents.single.key, document.key);
      expect(mention.documents.single.name, 'brief.pdf');
      expect(mention.documents.single.kind, 'pdf');
      expect(mention.documents.single.size, document.size);
      expect(mention.documents.single.extension, 'pdf');

      final unread = await b.messages.unread();
      expect(unread[port.id], 1);
      expect(await b.messages.markRead(port.id), isEmpty);
      expect(await b.messages.unread(), isEmpty);

      final picture = await b.messages.send(port.id, 'Screenshot', imagePath: pngPath);
      expect(picture.imageUrl, startsWith('/ports/messages/'));
      expect(picture.imageWidth, 1);
      expect(picture.imageHeight, 1);

      final image = await fetch(absoluteUrl(picture.imageUrl!), headers: a.services.api.authorization());
      expect(image.statusCode, 200);
      final stolen = await fetch(absoluteUrl(picture.imageUrl!), token: a.token);
      expect(stolen.statusCode, 401, reason: 'a bound token without the device signature must not work');
      expect(jsonDecode(stolen.body)['code'], 'device_proof_required');
      expect(image.headers['content-type'], 'image/webp');
      expect(image.bodyBytes, isNotEmpty);
      expect((await fetch(absoluteUrl(picture.imageUrl!))).statusCode, 401);

      final bare = await b.messages.send(port.id, '', imagePath: pngPath);
      expect(bare.content, isEmpty);
      expect(bare.imageUrl, isNotNull);
      await b.messages.delete(bare.id);

      final edited = await b.messages.edit(picture.id, 'Screenshot, edited');
      expect(edited.content, 'Screenshot, edited');
      expect(edited.imageUrl, picture.imageUrl);

      final list = await b.messages.page(port.id, 1);
      expect(list.hasMore, isFalse);
      expect(list.items.map((m) => m.id), containsAll([mention.id, picture.id]));
      expect(list.items.first.createdAt.isAfter(list.items.last.createdAt), isTrue);
      final events = list.items.where((m) => m.isEvent).toList();
      expect(events, isNotEmpty);
      expect(events.first.content, isNotEmpty);

      final threads = await a.messages.threads();
      final thread = threads.firstWhere((t) => t.id == port.id);
      expect(thread.port.uid, port.uid);
      expect(thread.last, isNotNull);

      final sources = await a.messages.mentionSources(port.id);
      expect(sources.where((s) => s.isTask).map((s) => s.key), contains(task.key));
      final docSource = sources.firstWhere((s) => !s.isTask && s.key == document.key);
      expect(docSource.label, 'brief.pdf');
      expect(docSource.kind, 'pdf');

      await b.messages.delete(picture.id);
      final deleted = (await b.messages.page(port.id, 1)).items.firstWhere((m) => m.id == picture.id);
      expect(deleted.isDeleted, isTrue);
      expect(deleted.content, isEmpty);
      expect(deleted.imageUrl, isNull);
    });

    test('finish a task', () async {
      await b.tasks.move(task.id, TaskGroup.done);
      task = await a.tasks.task(task.id);
      expect(task.group, TaskGroup.done);
      expect(task.done, isTrue);
      expect((await b.tasks.tasks(port: port.id)).where((t) => !t.done), isEmpty);
      expect((await a.ports.get(port.uid)).stats.done, 1);
    });

    test('closing a port pays the team', () async {
      final plan = await a.ports.closePlan(port.uid);
      expect(plan.paid, '500.00');
      expect(plan.currency, 'USD');
      expect(plan.feePercent, 0);
      expect(plan.feeTotal, '0.00');
      expect(plan.refund, '200.00');
      expect(plan.payouts.single.member, applicant.id);
      expect(plan.payouts.single.user.id, b.id);
      expect(plan.payouts.single.title, 'Developer');
      expect(plan.payouts.single.amount, '300.00');
      expect(plan.payouts.single.fee, '0.00');
      expect(plan.payouts.single.net, '300.00');

      final done = await a.ports.close(port.uid);
      expect(done, hasLength(2));
      final payout = done.firstWhere((t) => t.kind == 'payout');
      expect(payout.id, greaterThan(0));
      expect(payout.recipient.id, b.id);
      expect(payout.amount, '300.00');
      expect(payout.fee, '0.00');
      expect(payout.net, '300.00');
      expect(payout.currency, 'USD');
      expect(done.firstWhere((t) => t.kind == 'refund').net, '200.00');

      expect((await a.ports.transfers(port.id)), hasLength(2));
      final closed = await a.ports.get(port.uid);
      expect(closed.status, 'done');
      expect(closed.isClosed, isTrue);
      expect((await a.ports.list()).items.firstWhere((p) => p.uid == port.uid).isClosed, isTrue);

      final closedErrors = [
        await failure(a.messages.send(port.id, 'After closing')),
        await failure(a.ports.update(port.uid, {'name': 'Renamed'})),
        await failure(a.ports.upload(port.id, pngPath)),
        await failure(a.ports.invite(portId: port.id, username: a.username, title: 'x')),
        await failure(a.tasks.update(task.id, {'title': 'Renamed'})),
        await failure(a.tasks.startTimer(task.id)),
        await failure(a.tasks.create(TaskDraft(portId: port.id, title: 't', desc: '', type: TaskType.task, priority: TaskPriority.low, level: TaskLevel.easy, assigneeIds: const [], backlog: false))),
      ];
      for (final error in closedErrors) {
        expect(error.status, 403, reason: '$error');
        expect(error.code, 'port_closed', reason: '$error');
        expect(error.message, matches(cyrillic), reason: '$error');
      }
    });

    test('premium and verified badges', () async {
      await sql("update users_user set premium_until=now() + interval '1 day', verified_at=now() where username='${b.username}'");
      await b.auth.reload();
      final account = b.auth.account!;
      expect(account.isPremium, isTrue);
      expect(account.isVerified, isTrue);
      expect(account.json.date('premium_until'), isNotNull);
      final member = (await a.ports.members(port.id)).first;
      expect(member.user.verified, isTrue);
      await sql("update users_user set premium_until=null, verified_at=null where username='${b.username}'");
      await b.auth.reload();
    });

    test('notifications list, unread count and routes', () async {
      final total = await b.notifications.unreadCount();
      expect(total, greaterThan(0));
      final page = await b.notifications.page();
      expect(page.count, greaterThanOrEqualTo(total));
      expect(page.items, isNotEmpty);
      for (final note in page.items) {
        expect(note.id, greaterThan(0));
        expect(note.kind, isNotEmpty);
        expect(note.title, isNotEmpty);
        expect(note.isRead, isFalse);
        if (note.url.isNotEmpty) expect(routeForNotificationUrl(note.url), urlsWithoutScreen.contains(note.url) ? isNull : isNotNull, reason: note.url);
      }
      final withActor = page.items.firstWhere((n) => n.actor != null);
      expect(withActor.actor!.name, 'Anna Petrova');

      await b.notifications.markRead(withActor.id);
      expect(await b.notifications.unreadCount(), total - 1);
      expect((await b.notifications.page(unreadOnly: true)).items.map((n) => n.id), isNot(contains(withActor.id)));
      if (page.items.length > 1) {
        final older = await b.notifications.page(before: page.items.first.id);
        expect(older.items.every((n) => n.id < page.items.first.id), isTrue);
      }
      await b.notifications.markAllRead();
      expect(await b.notifications.unreadCount(), 0);

      final owner = await a.notifications.page();
      expect(owner.items, isNotEmpty);
      expect(owner.items.first.title, matches(cyrillic));
    });

    test('config and plan', () async {
      final config = await a.client.get<Json>('/config/', auth: false);
      expect(config.objects('languages'), isNotEmpty);

      await a.auth.reload();
      final account = a.auth.account!;
      final plan = await a.settings.plan(account.json.object('limits')!);
      for (final row in compareRows) {
        expect(plan.free.containsKey(row.key), isTrue, reason: 'free ${row.key}');
        expect(plan.premium.containsKey(row.key), isTrue, reason: 'premium ${row.key}');
      }
      for (final key in usageKeys) {
        expect(plan.usage.containsKey(key), isTrue, reason: 'usage $key');
        expect(plan.limits.containsKey(key), isTrue, reason: 'limit $key');
      }
      expect(plan.usage.integer('daily_ports'), greaterThan(0));
    });

    test('profile settings and account photo', () async {
      await b.settings.updateProfile({'first_name': 'Bobur', 'last_name': 'Karimov', 'bio': 'Backend engineer who ships', 'birthday': '1995-04-12', 'timezone': 'Asia/Tashkent'});
      await b.settings.uploadPhoto(photoPath);
      await b.auth.reload();
      final account = b.auth.account!;
      expect(account.json.string('birthday'), '1995-04-12');
      expect(account.json.string('timezone'), 'Asia/Tashkent');
      expect(account.json.string('bio'), 'Backend engineer who ships');
      await expectMediaFile(account.photo);
      final brief = (await a.ports.members(port.id)).first.user;
      expect(brief.photo, account.photo);
      await b.settings.deletePhoto();
      await b.auth.reload();
      expect(b.auth.account!.photo, isNull);
    });

    test('security: sessions, activity and guarded actions', () async {
      final security = await a.settings.security();
      expect(security.sessions.length, greaterThanOrEqualTo(2));
      final current = security.sessions.firstWhere((s) => s.current);
      expect(current.id, isNotEmpty);
      expect(current.platform, isNotEmpty);
      expect(current.ip, isNotEmpty);
      expect(current.lastActive, isNotNull);
      expect(current.trustedAt, isNotNull);
      expect(current.place, isNotEmpty);
      expect(security.trusted, isFalse);
      expect(security.activity, isNotEmpty);
      expect(security.activity.first.when, isNotNull);
      expect(security.activity.first.platform, isNotEmpty);
      expect(security.activity.first.ip, isNotEmpty);
      expect(security.activity.first.reset, isFalse);
      expect(security.activity.map((e) => e.result), contains(SignInResult.success));

      final other = security.sessions.firstWhere((s) => !s.current);
      expect((await failure(a.settings.revokeSession(other.id))).code, 'session_too_new');
      expect((await failure(a.settings.revokeOthers())).code, 'session_too_new');
      expect((await failure(a.settings.logoutEverywhere())).code, 'session_too_new');
      expect((await failure(a.settings.changePassword(current: password, password: '$password!', repeat: '$password!'))).code, 'session_too_new');
    });

    test('security: authenticator setup and two factor login', () async {
      final setup = await a.settings.startTotp(password);
      expect(setup.secret, isNotEmpty);
      expect(setup.uri, startsWith('otpauth://'));
      expect(setup.qr, startsWith('data:image/svg+xml'));
      expect(setup.svg, contains('<svg'));

      final codes = await a.settings.enableTotp(await totpCode(setup.secret));
      expect(codes, isNotEmpty);
      await a.auth.reload();
      expect(a.auth.account!.json.object('two_factor')!.flag('totp'), isTrue);

      final device = Actor(a.username, 'ru');
      final flow = await device.authApi.startLogin(a.username);
      final step = await device.auth.password(flow, password);
      expect(step.done, isFalse);
      expect(step.methods, contains('totp'));
      expect(step.methods, isNot(contains('recovery')));
      expect(device.auth.isSignedIn, isFalse);
      final recovery = await failure(device.auth.verify(flow, 'recovery', codes.first));
      expect(recovery.status, 400);
      expect(device.auth.isSignedIn, isFalse);
      final enabledAt = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      expect((await device.auth.verify(flow, 'totp', await totpCode(setup.secret, ahead: 1))).done, isTrue);
      expect(device.auth.isSignedIn, isTrue);
      expect(device.auth.account!.username, a.username);
      await device.auth.logout();

      final badDisable = await failure(a.settings.disableTotp(password: password, code: '000000'));
      expect(badDisable.code, 'wrong_code');
      final recoveryDisable = await failure(a.settings.disableTotp(password: password, code: codes[1]));
      expect(recoveryDisable.code, 'wrong_code');
      await Future<void>.delayed(Duration(seconds: 31 - enabledAt % 30));
      await a.settings.disableTotp(password: password, code: await totpCode(setup.secret, ahead: 1));
      await a.auth.reload();
      expect(a.auth.account!.json.object('two_factor')!.flag('totp'), isFalse);
    }, timeout: const Timeout(Duration(seconds: 90)));

    test('recovery code works only in forgot password', () async {
      await authQuiet();
      const fresh = 'Quiet-Meadow-Compass-77!';
      final c = Actor('e2ec$run', 'ru');
      await c.auth.signup(username: c.username, firstName: 'Clara', lastName: 'Saidova', password: password, language: 'ru');
      final setup = await c.settings.startTotp(password);
      final codes = await c.settings.enableTotp(await totpCode(setup.secret));

      final device = Actor(c.username, 'ru');
      final flow = await device.authApi.startLogin(c.username);
      expect((await device.auth.password(flow, password)).methods, ['totp']);
      expect((await failure(device.auth.verify(flow, 'recovery', codes.first))).status, 400);
      expect(device.auth.isSignedIn, isFalse);

      final guest = Actor(c.username, 'ru');
      final reset = await guest.authApi.startReset(c.username);
      await guest.authApi.resendReset(reset);
      final wrong = await failure(guest.authApi.confirmReset(reset: reset, code: 'aaaaa-aaaaa', password: fresh));
      expect(wrong.code, 'wrong_code');
      await guest.authApi.confirmReset(reset: reset, code: codes.first, password: fresh);

      final revoked = await failure(c.authApi.me());
      expect(revoked.status, 401);

      final after = Actor(c.username, 'ru');
      final oldPassword = await failure(after.auth.password(await after.authApi.startLogin(c.username), password));
      expect(oldPassword.code, 'wrong_password');
      final step = await after.auth.password(await after.authApi.startLogin(c.username), fresh);
      expect(step.done, isTrue);
      expect(after.auth.isSignedIn, isTrue);
      final twoFactor = after.auth.account!.json.object('two_factor')!;
      expect(twoFactor.flag('totp'), isFalse);
      expect(twoFactor.integer('recovery_codes_left'), 0);

      final reuse = await guest.authApi.startReset(c.username);
      expect((await failure(guest.authApi.confirmReset(reset: reuse, code: codes[1], password: password))).code, 'wrong_code');

      for (final actor in [c, device, guest, after]) {
        actor.services.api.close();
      }
    });

    test('security: phone link start, resend wait and unlink', () async {
      await authQuiet();
      final sent = await a.settings.requestPhone(phone: '+998901112233', password: password);
      expect(sent.maskedPhone, contains('*'));
      expect(sent.resendIn, greaterThan(0));
      expect(sent.botUrl, isNotEmpty);
      expect(sent.currentMethods, isEmpty);

      final soon = await failure(a.settings.requestPhone(phone: '+998901112233', password: password));
      expect(soon.code, 'too_soon');
      expect((soon.data['resend_in'] as num?)?.toInt(), greaterThan(0));

      final wrong = await failure(a.settings.verifyPhone(code: '000000'));
      expect(wrong.status, greaterThanOrEqualTo(400));
      expect(wrong.code, isNotEmpty);
      expect(wrong.message, isNotEmpty);

      expect(await a.authApi.startReset(a.username), isNotEmpty);

      expect(await b.settings.unlinkPhone(password: password), isNull);
      await b.auth.reload();
      expect(b.auth.account!.phoneVerified, isFalse);
      expect(b.auth.account!.json['phone_masked'], isNull);
    });

    test('logout revokes the session on the server', () async {
      final token = a.token!;
      await a.auth.logout();
      expect(a.auth.isSignedIn, isFalse);
      expect(a.token, isNull);
      expect((await fetch('${AppConfig.apiUrl}/auth/me/', token: token)).statusCode, 401);
      await b.auth.logout();
      expect(b.auth.status, AuthStatus.signedOut);
    });

    test('the app never sends X-Timezone', () {
      expect(sentHeaders, contains('x-portfly-client'));
      expect(sentHeaders, isNot(contains('x-timezone')));
    });

    test('every JSON key the app reads really came from the server', () {
      final readers = RegExp(
        r"\.(?:string|stringOrNull|integer|integerOrNull|number|flag|date|object|objects|codeOrNull|money|moneyOrNull)\('([a-z0-9_]+)'\)"
        r"|_money\(json, '([a-z0-9_]+)'\)"
        r"|\b(?:json|map|pair|error!\.data|error\.data|data\.usage|data\.limits)\['([a-z0-9_]+)'\]",
      );
      final read = <String, String>{};
      final sources = Directory('lib/features').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
      for (final file in sources) {
        for (final m in readers.allMatches(file.readAsStringSync())) {
          read[m[1] ?? m[2] ?? m[3]!] = file.path;
        }
      }
      expect(read, isNotEmpty);
      final missing = {
        for (final e in read.entries)
          if (!serverKeys.contains(e.key)) e.key: e.value,
      };
      expect(missing, isEmpty);
    });
  });
}
