import 'dart:async';
import 'dart:ui';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../core/network/error_text.dart';
import '../../../core/platform/mini_window.dart';
import '../../../l10n/l10n.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'timer_panel_state.dart';

const timerPanelMin = Size(200, 56);
const timerPanelMax = Size(380, 460);
const timerPanelSize = Size(300, 96);
const _boundsKey = 'portfly.timerPanel.bounds';
const _taskLimit = 30;
const _errorTime = Duration(seconds: 4);

/// Timer panelchasini boshqaradi: o'z timerim yursa ochadi, pauzada ham turadi, × bosilsa keyingi Start'gacha yopiq qoladi.
class TimerPanel {
  TimerPanel({required this.services, required this.window, required this.onOpen});

  final AppServices services;
  final MiniWindow window;
  final void Function(String route) onOpen;
  late final _api = TasksApi(services.api);
  TimerEntry? _last;
  bool _paused = false;
  int _pausedSeconds = 0;
  int? _dismissed;
  bool _open = false;
  List<PanelTask> _tasks = const [];
  int? _busy;
  String? _error;
  int _loads = 0;
  Timer? _errorTimer;

  bool get isOpen => _open;

  void start() {
    window
      ..onPost = _onPost
      ..onBounds = _saveBounds
      ..onClosed = _onClosed
      ..start();
    services.runningTimers.addListener(_sync);
    services.settings.addListener(_sync);
    services.auth.addListener(_sync);
    services.localWrites.addListener(_reload);
    _sync();
  }

  void _sync() {
    if (!services.settings.timerPanel || !services.auth.isSignedIn) {
      _last = null;
      _paused = false;
      _close();
      return;
    }
    final mine = services.myRunningTimer;
    if (mine != null) {
      final changed = _paused || _last?.id != mine.id;
      _last = mine;
      _paused = false;
      if (mine.id != _dismissed) _show();
      changed ? _reload() : _send();
    } else if (_last != null && !_paused) {
      _paused = true;
      _pausedSeconds = _last!.liveSeconds(DateTime.now());
      _reload();
    } else {
      _send();
    }
  }

  void _show() {
    if (_open) return;
    _open = true;
    unawaited(window.open(size: timerPanelSize, min: timerPanelMin, max: timerPanelMax, bounds: services.storage.readJson(_boundsKey)));
  }

  void _close() {
    if (!_open) return;
    _open = false;
    unawaited(window.close());
  }

  void _onClosed() {
    _open = false;
    _dismissed = _last?.id;
  }

  void _saveBounds(MiniMessage bounds) => services.storage.writeJson(_boundsKey, bounds);

  void _onPost(MiniMessage message) {
    final task = message['task'] as int?;
    switch (message['type']) {
      case 'ready':
        _send();
      case 'close':
        _dismissed = _last?.id;
        _close();
      case 'start' when task != null:
        unawaited(_act(task, start: true));
      case 'pause' when task != null:
        unawaited(_act(task, start: false));
      case 'open' when task != null:
        _openTask(task);
    }
  }

  Future<void> _act(int task, {required bool start}) async {
    if (_busy != null) return;
    _busy = task;
    _setError(null);
    _send();
    try {
      await (start ? _api.startTimer(task) : _api.pauseTimer(task));
      services.localWrites.value++;
      await services.refreshRunningTimers();
    } catch (e) {
      _setError(errorText(lookupAppLocalizations(services.settings.locale), e));
    } finally {
      _busy = null;
      _send();
    }
  }

  void _setError(String? text) {
    _errorTimer?.cancel();
    _error = text;
    if (text != null) {
      _errorTimer = Timer(_errorTime, () {
        _error = null;
        _send();
      });
    }
  }

  void _openTask(int id) {
    final task = [?_current, ..._tasks].where((t) => t.id == id).firstOrNull;
    if (task == null || task.portUid.isEmpty) return;
    onOpen(Uri(path: AppRoutes.port(task.portUid), queryParameters: {'tab': 'tasks', 'task': task.key}).toString());
  }

  PanelTask? get _current {
    final last = _last;
    if (last == null) return null;
    final listed = _tasks.where((t) => t.id == last.taskId).firstOrNull;
    return listed ?? PanelTask.ofEntry(last);
  }

  Future<void> _reload() async {
    if (!_open) return;
    final load = ++_loads;
    try {
      final (ports, tasks) = await (_api.teamPorts(), _api.tasks(status: 'task')).wait;
      final me = services.auth.account?.id;
      if (load != _loads || me == null) return;
      final names = {for (final p in ports) p.id: p.name};
      final mine = tasks.where((t) => t.trackable && t.isAssignedTo(me)).toList()
        ..sort((a, b) {
          if (a.running != b.running) return a.running ? -1 : 1;
          if (a.group != b.group) return a.group == TaskGroup.progress ? -1 : 1;
          return (b.updatedAt ?? b.syncedAt).compareTo(a.updatedAt ?? a.syncedAt);
        });
      _tasks = [for (final t in mine.take(_taskLimit)) PanelTask.of(t, names[t.portId] ?? '')];
    } catch (_) {
      if (load != _loads) return;
    }
    _send();
  }

  void _send() {
    if (!_open) return;
    final state = TimerPanelState(
      dark: services.settings.dark,
      locale: services.settings.locale.languageCode,
      current: _current,
      startedAt: _paused ? null : _last?.startedAt,
      pausedSeconds: _pausedSeconds,
      tasks: _tasks,
      sentAt: DateTime.now(),
      busy: _busy,
      error: _error,
    );
    unawaited(window.post({'type': 'state', ...state.toJson()}));
  }

  Future<void> dispose() async {
    _errorTimer?.cancel();
    services.runningTimers.removeListener(_sync);
    services.settings.removeListener(_sync);
    services.auth.removeListener(_sync);
    services.localWrites.removeListener(_reload);
    _close();
    await window.dispose();
  }
}
