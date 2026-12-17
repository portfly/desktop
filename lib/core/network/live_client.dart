import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'api_client.dart';

const _minDelay = Duration(seconds: 5);
const _maxDelay = Duration(minutes: 5);

/// Server har 25 soniyada `: ping` yuboradi. Shuncha jim turgan ulanish uzilgan (uyqu, tarmoq almashishi), faqat buni sezmagan.
const liveSilenceLimit = Duration(seconds: 70);

/// Server hodisasi: faqat nima o'zgargani (port chati, bildirishnoma) — ma'lumotning o'zi oddiy API orqali olinadi.
class LiveEvent {
  const LiveEvent({required this.type, this.id, this.port, this.action, this.again = false});

  factory LiveEvent.fromJson(Map<String, Object?> json, {bool again = false}) => LiveEvent(
    type: json['type'] as String? ?? '',
    id: (json['id'] as num?)?.toInt(),
    port: (json['port'] as num?)?.toInt(),
    action: json['action'] as String?,
    again: again,
  );

  final String type;
  final int? id;
  final int? port;
  final String? action;

  /// `ready` uzilishdan keyin keldi — oradagi hodisalar o'tkazib yuborilgan bo'lishi mumkin.
  final bool again;
}

/// /events/ (SSE) ga ulanib turadi. Ulanish uzilsa yoki server rad etsa — oshib boruvchi pauza bilan qayta ulanadi.
/// [connected] true bo'lganda ekranlar polling'ni to'xtatadi.
class LiveClient {
  LiveClient(this._api);

  final ApiClient _api;
  final connected = ValueNotifier<bool>(false);
  final _events = StreamController<LiveEvent>.broadcast();
  StreamSubscription<String>? _lines;
  Timer? _retry;
  Timer? _silence;
  Duration _delay = _minDelay;
  bool _running = false;
  bool _readyBefore = false;

  Stream<LiveEvent> get events => _events.stream;

  Stream<LiveEvent> of(Set<String> types) => events.where((e) => types.contains(e.type));

  void start() {
    if (_running) return;
    _running = true;
    _connect();
  }

  /// Ilova orqa fondan qaytdi: ulanish jimgina uzilgan bo'lishi mumkin — kutmasdan qayta ulanadi.
  void reconnect() {
    if (!_running) return;
    _retry?.cancel();
    _silence?.cancel();
    _lines?.cancel();
    _lines = null;
    connected.value = false;
    _delay = _minDelay;
    _connect();
  }

  void stop() {
    _running = false;
    _retry?.cancel();
    _silence?.cancel();
    _lines?.cancel();
    _lines = null;
    connected.value = false;
  }

  Future<void> _connect() async {
    try {
      final res = await _api.stream('/events/');
      if (!_running || res.statusCode != 200) {
        unawaited(res.stream.drain<void>().catchError((_) {}));
        _closed();
        return;
      }
      final parser = _SseParser(_dispatch);
      _watchSilence();
      _lines = res.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              _watchSilence();
              parser.add(line);
            },
            onDone: _closed,
            onError: (_) => _closed(),
            cancelOnError: true,
          );
    } catch (_) {
      _closed();
    }
  }

  void _watchSilence() {
    _silence?.cancel();
    _silence = Timer(liveSilenceLimit, reconnect);
  }

  void _dispatch(String data) {
    final Object? json;
    try {
      json = jsonDecode(data);
    } on FormatException {
      return;
    }
    if (json is! Map<String, Object?>) return;
    final ready = json['type'] == 'ready';
    final event = LiveEvent.fromJson(json, again: ready && _readyBefore);
    if (ready) {
      _readyBefore = true;
      connected.value = true;
      _delay = _minDelay;
    }
    _events.add(event);
  }

  void _closed() {
    _silence?.cancel();
    _lines = null;
    connected.value = false;
    if (!_running) return;
    _retry?.cancel();
    _retry = Timer(_delay, _connect);
    final next = _delay * 2;
    _delay = next > _maxDelay ? _maxDelay : next;
  }

  void dispose() {
    stop();
    connected.dispose();
    _events.close();
  }
}

/// text/event-stream qatorlari: `data:` lar bo'sh qatorda bitta hodisa bo'ladi; izoh (`:`), `event:`, `retry:` e'tiborsiz.
class _SseParser {
  _SseParser(this._onData);

  final void Function(String data) _onData;
  final _data = <String>[];

  void add(String line) {
    if (line.isEmpty) {
      if (_data.isNotEmpty) _onData(_data.join('\n'));
      _data.clear();
    } else if (line.startsWith('data:')) {
      _data.add(line.substring(5).trimLeft());
    }
  }
}
