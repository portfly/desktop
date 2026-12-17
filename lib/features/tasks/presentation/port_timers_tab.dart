import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/error_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../application/task_dates.dart';
import '../application/task_time.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'pick_sheet.dart';
import 'task_detail.dart';
import 'task_marks.dart';
import '../../../core/layout/page_width.dart';

const _periods = ['today', 'week', 'month', 'all'];
const _refreshEvery = Duration(seconds: 60);

class PortTimersTab extends StatefulWidget {
  const PortTimersTab({super.key, required this.portUid, required this.readOnly});

  final String portUid;
  final bool readOnly;

  @override
  State<PortTimersTab> createState() => _PortTimersTabState();
}

class _PortTimersTabState extends State<PortTimersTab> {
  late final TasksApi _api = TasksApi(AppServicesScope.of(context).api);
  PortRef? _port;
  TimerSummary? _summary;
  List<TimerEntry> _entries = const [];
  DateTime _entriesAt = DateTime.now();
  bool _hasMore = false;
  int _page = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  String _period = 'week';
  int? _userId;
  int? _pausing;
  int _request = 0;
  Timer? _refresher;

  int get _me => AppServicesScope.of(context).auth.account?.id ?? 0;
  bool get _manage => _port?.manage ?? false;

  @override
  void initState() {
    super.initState();
    _refresher = Timer.periodic(_refreshEvery, (_) => _reload(quiet: true));
    _reload();
  }

  @override
  void didUpdateWidget(PortTimersTab old) {
    super.didUpdateWidget(old);
    if (old.portUid != widget.portUid) {
      _port = null;
      _reload();
    }
  }

  @override
  void dispose() {
    _refresher?.cancel();
    super.dispose();
  }

  DateTime? get _since => _period == 'all' ? null : periodStart(_period, DateTime.now());

  Future<void> _reload({bool quiet = false}) async {
    final request = ++_request;
    if (!quiet) setState(() => _loading = true);
    try {
      final port = _port ?? await _api.port(widget.portUid);
      final userId = port.manage ? _userId : null;
      final results = await Future.wait([
        _api.timerSummary(portId: port.id, since: _since, userId: userId),
        _api.timerEntries(portId: port.id, since: _since, userId: userId),
      ]);
      if (!mounted || request != _request) return;
      final log = results[1] as TimerLog;
      setState(() {
        _port = port;
        _summary = results[0] as TimerSummary;
        _entries = log.items;
        _entriesAt = log.fetchedAt;
        _hasMore = log.hasMore;
        _page = 1;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        if (!quiet) _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    final port = _port;
    if (port == null || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final log = await _api.timerEntries(portId: port.id, since: _since, userId: _manage ? _userId : null, page: _page + 1);
      if (!mounted) return;
      final known = {for (final e in _entries) e.id};
      setState(() {
        _entries = [..._entries, ...log.items.where((e) => !known.contains(e.id))];
        _page += 1;
        _hasMore = log.hasMore;
      });
    } catch (e) {
      if (mounted) showToast(context, errorText(context.l10n, e), tone: ToastTone.error);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _pause(TimerEntry entry) async {
    if (_pausing != null) return;
    setState(() => _pausing = entry.taskId);
    final ok = await runAction(context, () => _api.pauseTimer(entry.taskId));
    if (!mounted) return;
    setState(() => _pausing = null);
    if (ok) _reload(quiet: true);
  }

  Future<void> _openTask(int id) async {
    final port = _port;
    if (port == null) return;
    TaskItem? task;
    await runAction(context, () async => task = await _api.task(id));
    if (task == null || !mounted) return;
    await showTaskDetail(
      context,
      api: _api,
      task: task!,
      port: widget.readOnly ? port.asClosed() : port,
      meId: _me,
      onChanged: (_) => _reload(quiet: true),
      onDeleted: () => _reload(quiet: true),
    );
  }

  Future<void> _pickMember() async {
    final port = _port;
    if (port == null) return;
    final l10n = context.l10n;
    final result = await pickOne<int>(
      context,
      title: l10n.taskTimersMember,
      selected: _userId ?? 0,
      options: [
        PickOption(value: 0, label: l10n.taskTimersEveryone),
        for (final m in port.team)
          PickOption(
            value: m.user.id,
            label: m.user.name,
            hint: m.title.isNotEmpty ? m.title : null,
            leading: UserAvatar(name: m.user.name, photo: m.user.photo, size: 28),
          ),
      ],
    );
    if (result == null || !mounted) return;
    setState(() => _userId = result == 0 ? null : result);
    _reload();
  }

  String _periodLabel(AppLocalizations l10n, String p) => switch (p) {
    'today' => l10n.dateToday,
    'week' => l10n.taskPeriodWeek,
    'month' => l10n.taskPeriodMonth,
    _ => l10n.taskPeriodAll,
  };

  String _periodHint(AppLocalizations l10n, String p) => switch (p) {
    'today' => l10n.taskPeriodTodayHint,
    'week' => l10n.taskPeriodWeekHint,
    'month' => l10n.taskPeriodMonthHint,
    _ => l10n.taskPeriodAllHint,
  };

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    if (_loading && summary == null) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: context.colors.accent));
    if (summary == null) {
      return Center(
        child: ErrorState(error: _error, onRetry: _reload),
      );
    }
    return RefreshIndicator(
      color: context.colors.accent,
      onRefresh: _reload,
      child: PageWidth(
        builder: (context, inset) => LiveClock(
          active: summary.running.isNotEmpty || _entries.any((e) => e.isRunning),
          builder: (context, now) => _content(context, summary, now, inset),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TimerSummary summary, DateTime now, EdgeInsets inset) {
    final l10n = context.l10n;
    final c = context.colors;
    final elapsed = now.difference(summary.fetchedAt).inSeconds.clamp(0, 1 << 31);
    final logElapsed = now.difference(_entriesAt).inSeconds.clamp(0, 1 << 31);
    final running = summary.running;
    final total = summary.total + running.length * elapsed;
    final users = [for (final u in summary.users) (user: u.user, seconds: u.seconds + (u.running ? elapsed : 0), running: u.running, entries: u.entries)];
    final liveTasks = <int, int>{};
    for (final r in running) {
      liveTasks[r.taskId] = (liveTasks[r.taskId] ?? 0) + 1;
    }
    final tasks = [for (final t in summary.tasks) (task: t, seconds: t.seconds + (liveTasks[t.id] ?? 0) * elapsed)];
    final userMax = users.fold<int>(1, (m, u) => u.seconds > m ? u.seconds : m);
    final taskMax = tasks.fold<int>(1, (m, t) => t.seconds > m ? t.seconds : m);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: inset + const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        ChipGroup<String>(
          scrollable: true,
          value: _period,
          onChanged: (v) {
            setState(() => _period = v);
            _reload();
          },
          options: [for (final p in _periods) ChoiceOption(value: p, label: _periodLabel(l10n, p))],
        ),
        const SizedBox(height: 10),
        if (_manage)
          PickerButton(
            text: _userId == null ? l10n.taskTimersEveryone : (_port?.member(_userId!)?.user.name ?? l10n.taskTimersEveryone),
            icon: AppIcons.user,
            onTap: _pickMember,
          )
        else
          Text(l10n.taskTimersOnlyYours, style: AppText.caption.copyWith(color: c.textMuted)),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Stat(label: l10n.taskTimersTracked, value: spentLabel(l10n, total), hint: _periodHint(l10n, _period)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(
                label: l10n.taskTimersRunning,
                value: '${running.length}',
                hint: running.isEmpty ? l10n.taskTimersNobody : l10n.taskTimersRunningHint(running.length),
                accent: running.isNotEmpty,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Stat(label: l10n.navTasks, value: '${tasks.length}', hint: l10n.taskTimersTasksHint(tasks.length)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _manage
                  ? _Stat(label: l10n.taskTimersPeople, value: '${users.length}', hint: l10n.taskTimersPeopleHint)
                  : _Stat(label: l10n.taskTimersEntries, value: '${users.isEmpty ? 0 : users.first.entries}', hint: l10n.taskTimersEntriesHint),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Card(
          title: l10n.taskTimersRunning,
          subtitle: l10n.taskTimersLive,
          child: running.isEmpty
              ? _Empty(text: l10n.taskTimersNoneRunning)
              : Column(
                  children: [
                    for (final r in running)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            UserAvatar(name: r.user.name, photo: r.user.photo, size: 32),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Pressable(
                                onTap: () => _openTask(r.taskId),
                                semanticLabel: '${r.taskKey} ${r.taskTitle}',
                                builder: (context, s) => Container(
                                  constraints: const BoxConstraints(minHeight: 44),
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        r.user.id == _me ? l10n.commonYou : r.user.name,
                                        style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                                      ),
                                      Text(
                                        '${r.taskKey} ${r.taskTitle}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.small.copyWith(color: s.active ? c.accent : c.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(stopwatchLabel(r.seconds + elapsed), style: AppText.title.copyWith(color: c.accent)),
                            if (r.user.id == _me) ...[
                              const SizedBox(width: 8),
                              AppButton(
                                label: l10n.taskPause,
                                icon: AppIcons.pause,
                                size: AppButtonSize.sm,
                                loading: _pausing == r.taskId,
                                onPressed: () => _pause(r),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        if (_manage) ...[
          const SizedBox(height: 14),
          _Card(
            title: l10n.taskTimersByMember,
            subtitle: _periodHint(l10n, _period),
            child: users.isEmpty
                ? _Empty(text: l10n.taskTimersNothing)
                : Column(
                    children: [
                      for (final u in users)
                        _Bar(
                          leading: UserAvatar(name: u.user.name, photo: u.user.photo, size: 24),
                          label: u.user.name,
                          live: u.running,
                          fraction: _share(u.seconds, userMax),
                          value: spentLabel(l10n, u.seconds),
                        ),
                    ],
                  ),
          ),
        ],
        const SizedBox(height: 14),
        _Card(
          title: l10n.taskTimersByTask,
          subtitle: _periodHint(l10n, _period),
          child: tasks.isEmpty
              ? _Empty(text: l10n.taskTimersNothing)
              : Column(
                  children: [
                    for (final t in tasks)
                      Pressable(
                        onTap: () => _openTask(t.task.id),
                        semanticLabel: '${t.task.key} ${t.task.title}',
                        builder: (context, s) => ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: _Bar(
                            label: '${t.task.key} ${t.task.title}',
                            strike: t.task.group == TaskGroup.done,
                            highlight: s.active,
                            fraction: _share(t.seconds, taskMax),
                            value: spentLabel(l10n, t.seconds),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        _Card(
          title: l10n.taskTimersLog,
          subtitle: l10n.taskTimersLogHint,
          child: _entries.isEmpty
              ? EmptyState(icon: AppIcons.clock, title: l10n.taskTimersLogEmpty, hint: widget.readOnly ? l10n.taskPortClosedNote : l10n.taskTimersLogEmptyHint)
              : Column(
                  children: [
                    for (final e in _entries)
                      Pressable(
                        onTap: () => _openTask(e.taskId),
                        semanticLabel: '${e.taskKey} ${e.taskTitle}',
                        builder: (context, s) => Container(
                          constraints: const BoxConstraints(minHeight: 56),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(color: s.active ? c.surface2 : Colors.transparent, borderRadius: AppRadius.all(AppRadius.md)),
                          child: Row(
                            children: [
                              UserAvatar(name: e.user.name, photo: e.user.photo, size: 32),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${e.taskKey} ${e.taskTitle}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                                    ),
                                    Text(
                                      '${e.user.id == _me ? l10n.commonYou : e.user.name} · ${context.formatDateTime(e.startedAt)} – ${_endLabel(context, e)}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.small.copyWith(color: c.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                e.isRunning ? stopwatchLabel(e.seconds + logElapsed) : spentLabel(l10n, e.seconds),
                                style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: e.isRunning ? c.accent : c.textStrong),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_hasMore) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: AppButton(label: l10n.showMore, loading: _loadingMore, onPressed: _loadMore),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  double _share(int seconds, int max) => (seconds / max).clamp(0.02, 1.0);

  String _endLabel(BuildContext context, TimerEntry e) {
    final end = e.endedAt;
    if (end == null) return context.l10n.taskTimersNow;
    final a = e.startedAt.toLocal();
    final b = end.toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day ? context.formatTime(end) : context.formatDateTime(end);
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.hint, this.accent = false});

  final String label;
  final String value;
  final String hint;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.xl),
        border: Border.all(color: c.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption.copyWith(color: c.textMuted)),
          const SizedBox(height: 4),
          Text(value, style: AppText.h2.copyWith(color: accent ? c.accent : c.textStrong)),
          const SizedBox(height: 2),
          Text(hint, style: AppText.small.copyWith(color: c.textDim)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.subtitle, required this.child});

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.xl),
        border: Border.all(color: c.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.title.copyWith(color: c.textStrong)),
          Text(subtitle, style: AppText.small.copyWith(color: c.textDim)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(text, style: AppText.caption.copyWith(color: context.colors.textMuted)),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.fraction, required this.value, this.leading, this.live = false, this.strike = false, this.highlight = false});

  final String label;
  final double fraction;
  final String value;
  final Widget? leading;
  final bool live;
  final bool strike;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 8)],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(color: highlight ? c.accent : c.text, decoration: strike ? TextDecoration.lineThrough : null),
                ),
              ),
              if (live)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                ),
              Text(
                value,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: AppRadius.all(3),
            child: Stack(
              children: [
                Container(height: 6, color: c.surface3),
                FractionallySizedBox(
                  widthFactor: fraction,
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(height: 6, color: c.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
