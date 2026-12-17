import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/core/network/api_client.dart';
import 'package:portfly_app/core/network/live_client.dart';

import 'api_client_test.dart' show Tokens;

void main() {
  test('parses the event stream, marks connected and sends the bearer token', () async {
    final body = StreamController<List<int>>();
    late http.BaseRequest seen;
    final api = ApiClient(
      baseUrl: 'http://x',
      tokens: Tokens(accessToken: 'a'),
      client: MockClient.streaming((request, _) async {
        seen = request;
        return http.StreamedResponse(body.stream, 200, headers: {'content-type': 'text/event-stream'});
      }),
    );
    final live = LiveClient(api);
    final events = <LiveEvent>[];
    live.events.listen(events.add);

    live.start();
    body.add(utf8.encode('retry: 5000\n\nevent: ready\ndata: {"type": "ready"}\n\n: ping\n\n'));
    body.add(utf8.encode('event: message\ndata: {"type": "message", "port": 7, "id": 9, "action": "created"}\n\n'));
    await pumpEventQueue();

    expect(seen.url.path, '/events/');
    expect(seen.headers['Authorization'], 'Bearer a');
    expect(seen.headers['Accept'], 'text/event-stream');
    expect(live.connected.value, isTrue);
    expect(events.map((e) => e.type), ['ready', 'message']);
    expect((events.last.port, events.last.id, events.last.action), (7, 9, 'created'));

    await body.close();
    await pumpEventQueue();
    expect(live.connected.value, isFalse);
    live.dispose();
  });

  testWidgets('a stream that went silent is opened again, pings keep it', (tester) async {
    final bodies = <StreamController<List<int>>>[];
    final live = LiveClient(
      ApiClient(
        baseUrl: 'http://x',
        client: MockClient.streaming((request, _) async {
          bodies.add(StreamController<List<int>>());
          return http.StreamedResponse(bodies.last.stream, 200);
        }),
      ),
    )..start();
    await tester.pump();
    bodies.last.add(utf8.encode('data: {"type": "ready"}\n\n'));
    await tester.pump();

    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 25));
      bodies.last.add(utf8.encode(': ping\n\n'));
      await tester.pump();
    }
    expect(bodies, hasLength(1));
    expect(live.connected.value, isTrue);

    await tester.pump(liveSilenceLimit);
    await tester.pump();
    expect(bodies, hasLength(2));
    expect(live.connected.value, isFalse);
    live.dispose();
  });

  test('refused stream stays disconnected and stop cancels the retry', () async {
    var calls = 0;
    final api = ApiClient(
      baseUrl: 'http://x',
      client: MockClient.streaming((request, _) async {
        calls++;
        return http.StreamedResponse(Stream.value(utf8.encode('{}')), 501);
      }),
    );
    final live = LiveClient(api)..start();
    await pumpEventQueue();
    expect(calls, 1);
    expect(live.connected.value, isFalse);
    live.dispose();
  });
}
