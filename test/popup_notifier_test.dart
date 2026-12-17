import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/core/platform/popup_notifier.dart';
import 'package:portfly_app/core/platform/popup_painter.dart';
import 'package:portfly_app/core/platform/system_notifier.dart';
import 'package:portfly_app/core/theme/app_colors.dart';

PopupStyle _style([TextDirection direction = TextDirection.ltr]) => (colors: AppColors.light, direction: direction);

const _face = (name: 'Sara Yusupova', photo: null);

void main() {
  testWidgets('the popup is drawn at the screen scale and sent to the window', (tester) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(popupChannel, (call) async {
      calls.add(call);
      return call.method == 'scale' ? 1.5 : null;
    });
    final notifier = PopupNotifier(style: _style);
    await tester.runAsync(() => notifier.show(id: 7, title: 'Sara', body: 'Hello', payload: 'data', face: _face));

    expect(calls.map((c) => c.method), ['scale', 'show']);
    final sent = calls.last.arguments as Map;
    expect((sent['id'], sent['payload'], sent['width']), (7, 'data', 558));
    expect((sent['pixels'] as List).length, (sent['width'] as int) * (sent['height'] as int) * 4);
    expect((sent['card'] as List).first, 24);
  });

  testWidgets('a cancelled popup never appears and the newest of two wins', (tester) async {
    final shown = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(popupChannel, (call) async {
      if (call.method == 'show') shown.add((call.arguments as Map)['payload']);
      return call.method == 'scale' ? 1.0 : null;
    });
    final notifier = PopupNotifier(style: _style);
    Future<void> show(int id, String payload) => notifier.show(id: id, title: 'T', body: 'B', payload: payload, face: _face);
    await tester.runAsync(() => Future.wait([show(1, 'old'), show(1, 'new'), show(2, 'gone'), notifier.cancel(2)]));
    expect(shown, ['new']);
  });

  testWidgets('a click on the popup is passed on', (tester) async {
    final taps = <String>[];
    await PopupNotifier(style: _style).start((payload, _) => taps.add(payload));
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      popupChannel.name,
      const StandardMethodCodec().encodeMethodCall(const MethodCall('tap', 'data')),
      (_) {},
    );
    expect(taps, ['data']);
  });

  testWidgets('long text keeps the popup small, Arabic moves the close button', (tester) async {
    Future<PopupImage> paint(String body, [TextDirection direction = TextDirection.ltr]) async =>
        (await tester.runAsync(() => paintPopup(title: 'T' * 300, body: body, face: _face, style: _style(direction), scale: 1)))!;
    final long = await paint('word ' * 200);
    final longer = await paint('word ' * 2000);
    expect(long.height, longer.height);
    expect(long.close.left, greaterThan(long.card.center.dx));
    expect((await paint('x', TextDirection.rtl)).close.right, lessThan(long.card.center.dx));
  });
}
