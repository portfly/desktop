import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:portfly_app/app/app_services.dart';
import 'package:portfly_app/core/platform/window_mode.dart';
import 'package:portfly_app/core/widgets/refresh_on_show.dart';

import 'support/memory_store.dart';
import 'support/shell_harness.dart';

AppServices signedIn() {
  final store = MemoryStore()..json['portfly.session'] = {'access': 'a', 'refresh': 'r', 'account': accountJson()};
  final client = MockClient((r) async => jsonReply(r.url.path == '/auth/me/' ? accountJson() : {'id': 1}));
  final services = AppServices.create(storage: store, baseUrl: 'http://x', window: NoopWindowMode(), deviceLanguage: 'en', httpClient: client)..auth.restore();
  addTearDown(services.dispose);
  return services;
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.changes, required this.active, required this.onShow});

  final ValueNotifier<int> changes;
  final int active;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: [
        TickerMode(
          enabled: active == 0,
          child: RefreshOnShow(changes: changes, onShow: onShow, child: const SizedBox()),
        ),
      ],
    ),
  );
}

void main() {
  test('port and task writes are counted, reads and chat are not', () async {
    final services = signedIn();
    await services.api.post<Object?>('/ports/tasks/', {'port': 7, 'title': '11111'});
    await services.api.patch<Object?>('/ports/tasks/1/', {'group': 'done'});
    expect(services.localWrites.value, 2);

    await services.api.get<Object?>('/ports/tasks/');
    await services.api.post<Object?>('/ports/messages/', {'port': 7, 'content': 'hi'});
    await services.api.post<Object?>('/notifications/read-all/');
    expect(services.localWrites.value, 2);
  });

  testWidgets('a hidden tab refreshes when shown after a write, the visible one does not', (tester) async {
    final changes = ValueNotifier<int>(0);
    var shown = 0;
    Widget tabs(int active) => _Tabs(changes: changes, active: active, onShow: () => shown++);

    await tester.pumpWidget(tabs(0));
    changes.value++;
    await tester.pump();
    expect(shown, 0);

    await tester.pumpWidget(tabs(1));
    await tester.pumpWidget(tabs(0));
    await tester.pump();
    expect(shown, 0);

    await tester.pumpWidget(tabs(1));
    changes.value++;
    await tester.pumpWidget(tabs(0));
    await tester.pump();
    expect(shown, 1);
  });
}
