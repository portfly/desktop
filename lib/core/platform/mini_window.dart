import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef MiniMessage = Map<String, Object?>;

const miniChannel = MethodChannel('portfly/mini');

/// Asosiy oynadan boshqariladigan kichik oyna (timer panelchasi). Panelcha o'z Flutter dvigatelida ishlaydi, xabarlar shu kanal orqali boradi.
class MiniWindow {
  MiniWindow({this.channel = miniChannel});

  final MethodChannel channel;
  ValueChanged<MiniMessage>? onPost;
  ValueChanged<MiniMessage>? onBounds;
  VoidCallback? onClosed;

  void start() {
    channel.setMethodCallHandler((call) async {
      final args = call.arguments;
      switch (call.method) {
        case 'post' when args is Map:
          onPost?.call(args.cast<String, Object?>());
        case 'bounds' when args is Map:
          onBounds?.call(args.cast<String, Object?>());
        case 'closed':
          onClosed?.call();
      }
    });
  }

  Future<void> open({required Size size, required Size min, required Size max, MiniMessage? bounds}) =>
      _run('open', {'size': _size(size), 'min': _size(min), 'max': _size(max), 'bounds': ?bounds});

  Future<void> close() => _run('close');

  Future<void> post(MiniMessage message) => _run('post', message);

  Future<void> dispose() async => channel.setMethodCallHandler(null);

  MiniMessage _size(Size size) => {'width': size.width, 'height': size.height};

  Future<void> _run(String method, [Object? arguments]) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } catch (e) {
      debugPrint('MiniWindow: $e');
    }
  }
}
