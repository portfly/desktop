import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/core/network/api_client.dart';
import 'package:portfly_app/features/ports/data/document_download.dart';
import 'package:portfly_app/features/ports/data/money_text.dart';
import 'package:portfly_app/features/ports/data/port_models.dart';
import 'package:portfly_app/features/ports/data/ports_api.dart';

import 'support/ports_harness.dart';

PortsApi apiFor(Object? Function(String method, String path, Map<String, String> query) handler, [List<String>? log]) {
  final client = MockClient((request) async {
    log?.add('${request.method} ${request.url.path}?${request.url.query}');
    return jsonResponse(handler(request.method, request.url.path, request.url.queryParameters));
  });
  return PortsApi(ApiClient(client: client, baseUrl: 'http://x'));
}

void main() {
  test('documents download from the API host into a safe file name', () async {
    late Uri seen;
    final api = ApiClient(
      client: MockClient((request) async {
        seen = request.url;
        return http.Response.bytes([1, 2, 3], 200);
      }),
    );
    final path = await downloadDocument(api: api, url: '/ports/documents/5/download/?inline=1', name: 'a/b.pdf');
    expect(seen.toString(), 'https://api.portfly.me/ports/documents/5/download/?inline=1');
    expect(path, endsWith('a_b.pdf'));
    expect(File(path).readAsBytesSync(), [1, 2, 3]);
    await File(path).parent.delete(recursive: true);
  });

  group('Port', () {
    test('parses the owner view', () {
      final port = Port(portJson());
      expect(port.uid, 'abcdefghijk');
      expect(port.isOwner, true);
      expect(port.isTeam, true);
      expect(port.canManage, true);
      expect(port.isClosed, false);
      expect(port.budget, '1500.00');
      expect(port.paidAmount, '0.00');
      expect(port.team.length, 2);
      expect(port.team.last.user.name, 'Member Two');
      expect(port.stats.open, 3);
      expect(port.stats.percent, 25);
      expect(port.deadlineDate, DateTime(2030, 1, 15));
    });

    test('a visitor has no paid amount and is not on the team', () {
      final port = Port(portJson(role: 'request'));
      expect(port.paidAmount, null);
      expect(port.isVisitor, true);
      expect(port.canManage, false);
    });

    test('an accepted admin manages but does not own', () {
      final port = Port(portJson(role: 'accepted', isAdmin: true, status: 'done'));
      expect(port.isOwner, false);
      expect(port.canManage, true);
      expect(port.isClosed, true);
    });

    test('numeric money from the server stays text', () {
      final port = Port({...portJson(), 'budget': 1500});
      expect(port.budget, '1500');
    });
  });

  group('money text', () {
    test('formats server strings without doubles', () {
      expect(moneyText('1500.00', 'USD'), '1 500 USD');
      expect(moneyText('1234.50', 'USD'), '1 234.50 USD');
      expect(moneyText(null, 'USD'), '');
      expect(parseCents('12.5'), 1250);
      expect(unpaidCents('1500.00', '400.25'), 109975);
      expect(unpaidCents('100.00', '150.00'), 0);
      expect(percentOf('750.00', '1500.00'), 50);
      expect(hasAmount('0.00'), false);
      expect(hasAmount('0.01'), true);
    });
  });

  group('PortsApi', () {
    test('list reads a DRF page whose next is a URL', () async {
      final log = <String>[];
      final api = apiFor((m, p, q) => page([portJson(), portJson(id: 8, uid: 'bbbbbbbbbbb')], more: true), log);
      final res = await api.list(status: 'track', search: 'mob', page: 2);
      expect(res.items.map((p) => p.id), [7, 8]);
      expect(res.hasMore, true);
      expect(log.single, contains('role=team'));
      expect(log.single, contains('status=track'));
      expect(log.single, contains('search=mob'));
      expect(log.single, contains('page=2'));
    });

    test('members fetches every page', () async {
      var calls = 0;
      final api = apiFor((m, p, q) {
        calls++;
        return page([
          {
            'id': calls,
            'user': userJson(calls, 'u$calls', 'U $calls'),
            'status': 'request',
            'title': 'Dev',
            'note': 'hi',
            'bid': '300.00',
            'days': 5,
            'currency': 'USD',
            'offer': null,
          },
        ], more: calls < 2);
      });
      final members = await api.members(7);
      expect(members.length, 2);
      expect(members.first.bid, '300.00');
      expect(members.first.days, 5);
      expect(members.first.offer, null);
    });

    test('hiring info and offers', () async {
      final api = apiFor((m, p, q) {
        if (p.endsWith('/offers/')) {
          return [
            {'id': 1, 'amount': '200.00', 'note': 'n', 'status': 'declined', 'responded_at': '2030-01-03T10:00:00Z', 'created_at': '2030-01-02T10:00:00Z'},
          ];
        }
        return {
          'member': {
            'id': 5,
            'user': userJson(2, 'member_two', 'Member Two'),
            'status': 'candidate',
            'title': 'Designer',
            'currency': 'USD',
            'offer': {'id': 3, 'amount': '250.00', 'note': '', 'created_at': '2030-01-02T10:00:00Z'},
          },
          'port': {'id': 7, 'uid': 'abcdefghijk', 'name': 'Mobile redesign', 'budget': '1500.00', 'currency': 'USD', 'payment_verified': true},
          'owner': userJson(1, 'owner_one', 'Owner One'),
          'side': 'owner',
          'is_open': true,
          'available': '1000.00',
        };
      });
      final info = await api.hiring(5);
      expect(info.isOwnerSide, true);
      expect(info.paymentVerified, true);
      expect(info.available, '1000.00');
      expect(info.member.offer!.amount, '250.00');
      final offers = await api.offers(5);
      expect(offers.single.status, 'declined');
      expect(offers.single.respondedAt, isNotNull);
    });

    test('close plan and transfers', () async {
      final api = apiFor((m, p, q) {
        if (m == 'POST') {
          return [
            {
              'id': 1,
              'recipient': userJson(2, 'member_two', 'Member Two'),
              'kind': 'payout',
              'amount': '500.00',
              'fee': '25.00',
              'net': '475.00',
              'currency': 'USD',
            },
          ];
        }
        return {
          'paid': '1500.00',
          'currency': 'USD',
          'fee_percent': 5,
          'fee_total': '25.00',
          'refund': '1000.00',
          'payouts': [
            {'member': 4, 'user': userJson(2, 'member_two', 'Member Two'), 'title': 'Designer', 'amount': '500.00', 'fee': '25.00', 'net': '475.00'},
          ],
        };
      });
      final plan = await api.closePlan('abcdefghijk');
      expect(plan.feePercent, 5);
      expect(plan.payouts.single.net, '475.00');
      expect(plan.refund, '1000.00');
      final transfers = await api.close('abcdefghijk');
      expect(transfers.single.kind, 'payout');
      expect(transfers.single.net, '475.00');
    });

    test('documents parse key, kind and size', () async {
      final api = apiFor(
        (m, p, q) => page([
          {
            'id': 1,
            'key': 'MFR',
            'name': 'spec.pdf',
            'kind': 'pdf',
            'size': 2048,
            'extension': 'pdf',
            'url': '/ports/documents/1/download/',
            'user': userJson(1, 'owner_one', 'Owner One'),
            'created_at': '2030-01-02T10:00:00Z',
          },
        ]),
      );
      final docs = await api.documents(7);
      expect(docs.single.key, 'MFR');
      expect(docs.single.size, 2048);
      expect(docs.single.user!.username, 'owner_one');
    });

    test('create sends the form body', () async {
      String? body;
      final client = MockClient((request) async {
        body = request.body;
        return jsonResponse(portJson(), 201);
      });
      final port = await PortsApi(ApiClient(client: client, baseUrl: 'http://x'))
          .create(name: 'A', desc: '', visibility: 'link', budget: '20', deadline: '2030-02-01');
      expect(port.uid, 'abcdefghijk');
      expect(body, contains('"budget":"20"'));
      expect(body, contains('"visibility":"link"'));
      expect(body, contains('"deadline":"2030-02-01"'));
    });
  });
}
