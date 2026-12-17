import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../app/shell/toolbar_scope.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/layout/toolbar_density.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/refresh_on_show.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/side_pane.dart';
import '../../../l10n/l10n.dart';
import '../application/task_filters.dart';
import '../application/task_time.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import '../../ports/presentation/widgets/port_layout.dart';
import 'board_card.dart';
import 'pick_sheet.dart';
import 'task_detail.dart';
import 'task_editor.dart';
import 'task_labels.dart';
import 'task_marks.dart';
import 'task_overview.dart';
import 'task_quick_add.dart';
import 'task_row.dart';

const _scopeKey = 'portfly.tasks.scope';
const _tableWidth = 760.0;

class _Loaded {
  const _Loaded(this.ports, this.tasks);

  final List<PortRef> ports;
  final List<TaskItem> tasks;
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final AppServices _services = AppServicesScope.of(context);
  late final TasksApi _api = TasksApi(_services.api);
  int _shown = 0;

  Future<_Loaded> _load() async {
    final results = await Future.wait([_api.teamPorts(), _api.tasks(status: 'task')]);
    return _Loaded(results[0] as List<PortRef>, results[1] as List<TaskItem>);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshOnShow(
      changes: _services.localWrites,
      onShow: () => setState(() => _shown++),
      child: AppScaffold(
        title: context.l10n.taskScreenTitle,
        body: AsyncView<_Loaded>(
          load: _load,
          refresh: _services.portChanges,
          reloadKey: _shown,
          builder: (context, data, reload) => _TasksContent(api: _api, data: data, reload: reload),
        ),
      ),
    );
  }
}

class _TasksContent extends StatefulWidget {
  const _TasksContent({required this.api, required this.data, required this.reload});

  final TasksApi api;
  final _Loaded data;
  final Future<void> Function() reload;

  @override
  State<_TasksContent> createState() => _TasksContentState();
}

class _TasksContentState extends State<_TasksContent> {
  late List<TaskItem> _all = widget.data.tasks;
  MyTab _tab = MyTab.active;
  TaskFilter _filter = const TaskFilter();
  bool _team = true;
  int? _quickPort;
  int? _timerBusy;
  int? _openId;
  final Set<TaskGroup> _collapsed = {};

  int get _me => AppServicesScope.of(context).auth.account?.id ?? 0;

  List<PortRef> get _ports => widget.data.ports;

  PortRef? _portOf(int id) {
    for (final p in _ports) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<PortRef> get _writable => [
    for (final p in _ports)
      if (p.manage && !p.closed) p,
  ];

  bool get _canOversee => _ports.any((p) => p.manage);

  bool get _teamScope => _canOversee && _team;

  List<TaskItem> get _tasks => _teamScope
      ? _all
      : [
          for (final t in _all)
            if (t.isAssignedTo(_me)) t,
        ];

  @override
  void initState() {
    super.initState();
    _team = AppServicesScope.of(context).storage.readString(_scopeKey) != 'mine';
    _quickPort = _writable.isEmpty ? null : _writable.first.id;
  }

  @override
  void didUpdateWidget(_TasksContent old) {
    super.didUpdateWidget(old);
    if (!identical(old.data, widget.data)) {
      _all = widget.data.tasks;
      if (_quickPort == null || _portOf(_quickPort!) == null) _quickPort = _writable.isEmpty ? null : _writable.first.id;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _replace(TaskItem updated) {
    setState(() {
      final rest = [
        for (final t in _all)
          if (t.id != updated.id) t,
      ];
      if (updated.backlog) {
        _all = rest;
        return;
      }
      final i = _all.indexWhere((t) => t.id == updated.id);
      _all = i >= 0 ? ([..._all]..[i] = updated) : [updated, ...rest];
    });
  }

  void _remove(int id) => setState(
    () => _all = [
      for (final t in _all)
        if (t.id != id) t,
    ],
  );

  void _setScope(bool team) {
    setState(() => _team = team);
    AppServicesScope.of(context).storage.writeString(_scopeKey, team ? 'team' : 'mine');
  }

  Future<void> _create() async {
    final created = await showTaskEditor(context, api: widget.api, ports: _writable, meId: _me, portId: _filter.portId ?? _quickPort);
    if (created == null || !mounted) return;
    _replace(created);
    setState(() => _tab = MyTab.active);
  }

  void _quickCreated(TaskItem task) {
    if (!_teamScope && !task.isAssignedTo(_me)) _setScope(true);
    _replace(task);
  }

  Future<void> _timer(TaskItem task, bool start) async {
    if (_timerBusy != null) return;
    setState(() => _timerBusy = task.id);
    TaskItem? updated;
    await runAction(context, () async => updated = start ? await widget.api.startTimer(task.id) : await widget.api.pauseTimer(task.id));
    if (!mounted) return;
    setState(() => _timerBusy = null);
    if (updated != null) {
      if (start) _pauseOthers(task.id);
      _replace(updated!);
      AppServicesScope.of(context).refreshRunningTimers();
    }
  }

  Future<void> _pauseEntry(TimerEntry entry) async {
    if (_timerBusy != null) return;
    setState(() => _timerBusy = entry.taskId);
    TaskItem? updated;
    await runAction(context, () async => updated = await widget.api.pauseTimer(entry.taskId));
    if (!mounted) return;
    setState(() => _timerBusy = null);
    if (updated != null && _all.any((t) => t.id == entry.taskId)) _replace(updated!);
    AppServicesScope.of(context).refreshRunningTimers();
  }

  void _openEntry(TimerEntry entry) {
    for (final t in _all) {
      if (t.id == entry.taskId) {
        _open(t);
        return;
      }
    }
  }

  void _pauseOthers(int keep) {
    final now = DateTime.now();
    setState(() => _all = [for (final t in _all) t.id != keep && t.running ? t.paused(now) : t]);
  }

  Future<void> _reopen(TaskItem task) async {
    if (_timerBusy != null) return;
    setState(() => _timerBusy = task.id);
    TaskItem? updated;
    await runAction(context, () async => updated = await widget.api.move(task.id, TaskGroup.todo));
    if (!mounted) return;
    setState(() => _timerBusy = null);
    if (updated != null) _replace(updated!);
  }

  TaskItem? get _opened => _openId == null ? null : _all.where((t) => t.id == _openId).firstOrNull;

  List<TaskItem> get _visible => [
    for (final g in groupByStatus(applyFilter(inTab(_tasks, _tab), _filter), _tab))
      if (!_collapsed.contains(g.group)) ...g.tasks,
  ];

  void _step(int delta) {
    final list = _visible;
    final i = list.indexWhere((t) => t.id == _openId);
    final next = i + delta;
    if (i < 0 || next < 0 || next >= list.length) return;
    setState(() => _openId = list[next].id);
  }

  Widget? _detailPanel() {
    final task = _opened;
    if (task == null) return null;
    return TaskDetail(
      key: ValueKey(task.id),
      api: widget.api,
      task: task,
      port: _portOf(task.portId),
      meId: _me,
      onChanged: _replace,
      onDeleted: () => _remove(task.id),
      onTimerStarted: () => _pauseOthers(task.id),
      onClose: () => setState(() => _openId = null),
    );
  }

  bool get _split => context.boardWide && MediaQuery.sizeOf(context).width >= sidePaneSplitWidth;

  void _open(TaskItem task) {
    if (_split) {
      setState(() => _openId = _openId == task.id ? null : task.id);
      return;
    }
    showTaskDetail(
      context,
      api: widget.api,
      task: task,
      port: _portOf(task.portId),
      meId: _me,
      onChanged: _replace,
      onDeleted: () => _remove(task.id),
      onTimerStarted: () => _pauseOthers(task.id),
    );
  }

  Widget? _action(TaskItem task) {
    final l10n = context.l10n;
    final port = _portOf(task.portId);
    final closed = port?.closed ?? false;
    final canAct = !closed && ((port?.manage ?? false) || task.isAssignedTo(_me));
    final busy = _timerBusy == task.id;
    if (task.done) {
      return canAct ? AppIconButton(icon: AppIcons.rotateCcw, label: l10n.taskReopen, onPressed: busy ? null : () => _reopen(task)) : null;
    }
    if (task.running) {
      return TaskPlayButton(running: true, label: l10n.taskPause, onPressed: busy ? null : () => _timer(task, false));
    }
    if (!canAct || !task.trackable) return null;
    return TaskPlayButton(label: task.timeSpent > 0 ? l10n.taskResume : l10n.commonStart, onPressed: busy ? null : () => _timer(task, true));
  }

  bool get _filtered => _filter.active;

  Map<int, String> _taskPorts(List<TaskItem> tasks) => {for (final t in tasks) t.portId: _portOf(t.portId)?.name ?? t.portUid};

  @override
  Widget build(BuildContext context) {
    if (!context.boardWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _compactToolbar(),
          Expanded(child: _list()),
        ],
      );
    }
    final split = _split;
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(),
        Expanded(child: _list(split: split)),
      ],
    );
    if (!split) return main;
    return SidePaneHost(
      store: AppServicesScope.of(context).storage,
      panel: _detailPanel(),
      panelKey: _openId,
      idle: _overview(pane: true),
      onClose: () => setState(() => _openId = null),
      onStep: _step,
      child: main,
    );
  }

  Widget _toolbar() {
    final l10n = context.l10n;
    final c = context.colors;
    final tasks = _tasks;
    return ToolbarScope(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChipGroup<MyTab>(
                    value: _tab,
                    onChanged: (v) => setState(() => _tab = v),
                    options: [for (final tab in MyTab.values) ChoiceOption(value: tab, label: _tabLabel(l10n, tab), count: tabCount(tasks, tab))],
                  ),
                  if (tasks.isNotEmpty) ...[Container(width: 1, height: 24, margin: const EdgeInsets.symmetric(horizontal: 10), color: c.border), _filters()],
                ],
              ),
            ),
          ),
          if (_canOversee) ...[
            const SizedBox(width: 12),
            SegmentedControl<bool>(
              value: _teamScope,
              onChanged: _setScope,
              options: [
                ChoiceOption(value: false, label: l10n.taskScopeMine, icon: AppIcons.user),
                ChoiceOption(value: true, label: l10n.commonTeam, icon: AppIcons.users),
              ],
            ),
          ],
          if (_writable.isNotEmpty) ...[const SizedBox(width: 12), AppButton.primary(label: l10n.commonNewTask, icon: AppIcons.plus, onPressed: _create)],
        ],
      ),
    );
  }

  Future<void> _pickFilterPort(List<MapEntry<int, String>> ports) async {
    final l10n = context.l10n;
    const all = 0;
    final id = await pickOne<int>(
      context,
      title: l10n.commonPort,
      selected: _filter.portId ?? all,
      options: [
        PickOption(value: all, label: l10n.taskAllPorts, leading: const AppIcon(AppIcons.briefcase, size: 20)),
        for (final p in ports)
          PickOption(
            value: p.key,
            label: p.value,
            leading: PortLogo(name: p.value, id: p.key, size: 24),
          ),
      ],
    );
    if (id == null || !mounted) return;
    setState(() => _filter = id == all ? _filter.copyWith(clearPort: true) : _filter.copyWith(portId: id));
  }

  Widget _filters() {
    final l10n = context.l10n;
    final ports = _taskPorts(_tasks).entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    final c = context.colors;
    final picked = ports.where((p) => p.key == _filter.portId).firstOrNull;
    return Row(
      children: [
        if (ports.length > 1) ...[
          SelectButton(
            label: picked == null ? l10n.taskAllPorts : picked.value,
            leading: picked == null
                ? AppIcon(AppIcons.briefcase, size: 16, strokeWidth: 1.9, color: c.textMuted)
                : PortLogo(name: picked.value, id: picked.key, size: 24),
            active: picked != null,
            onTap: () => _pickFilterPort(ports),
          ),
          const SizedBox(width: 8),
        ],
        _FilterChip(
          label: l10n.taskFilterHigh,
          leading: const PriorityMark(priority: TaskPriority.high, size: 14),
          active: _filter.highOnly,
          onTap: () => setState(() => _filter = _filter.copyWith(highOnly: !_filter.highOnly)),
        ),
      ],
    );
  }

  Widget _overview({required bool pane}) {
    final overview = TaskOverview(
      tasks: _tasks,
      team: _teamScope,
      portName: (id) => _portOf(id)?.name ?? '',
      onPick: (group) => setState(() => _tab = _tabOf(group)),
      tip: pane ? context.l10n.taskSelectHint : null,
    );
    return pane ? SidePane(child: overview) : PaneCard(child: overview);
  }

  MyTab _tabOf(TaskGroup group) => switch (group) {
    TaskGroup.todo => MyTab.active,
    TaskGroup.done => MyTab.done,
    _ => MyTab.doing,
  };

  Widget _compactToolbar() {
    final l10n = context.l10n;
    final c = context.colors;
    final tasks = _tasks;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16, context.screenSize.isCompact ? 2 : 10, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: ChipGroup<MyTab>(
              scrollable: true,
              value: _tab,
              onChanged: (v) => setState(() => _tab = v),
              options: [for (final tab in MyTab.values) ChoiceOption(value: tab, label: _tabLabel(l10n, tab), count: tabCount(tasks, tab))],
            ),
          ),
          const SizedBox(width: 6),
          AppIconButton(icon: AppIcons.filter, label: l10n.taskFilters, dot: _filtered, color: _filtered ? c.link : null, onPressed: _openFilters),
          if (_writable.isNotEmpty) AppIconButton(icon: AppIcons.plus, label: l10n.commonNewTask, color: c.link, onPressed: _create),
        ],
      ),
    );
  }

  void _openFilters() {
    final l10n = context.l10n;
    showAppModal<void>(
      context,
      builder: (_) => AppModal(
        title: l10n.taskFilters,
        child: StatefulBuilder(
          builder: (_, refresh) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _panel((change) {
              setState(change);
              refresh(() {});
            }),
          ),
        ),
      ),
    );
  }

  List<Widget> _panel(void Function(VoidCallback) update) {
    final l10n = context.l10n;
    final tasks = _tasks;
    final ports = _taskPorts(tasks).entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    return [
      if (_canOversee) ...[
        SegmentedControl<bool>(
          expand: true,
          value: _teamScope,
          onChanged: (team) => update(() => _setScope(team)),
          style: SegmentedStyle.raised,
          options: [
            ChoiceOption(value: false, label: l10n.taskScopeMine, icon: AppIcons.user),
            ChoiceOption(value: true, label: l10n.commonTeam, icon: AppIcons.users),
          ],
        ),
        const SizedBox(height: 14),
      ],
      if (ports.length > 1) ...[
        SectionLabel(l10n.commonPort),
        const SizedBox(height: 6),
        _SideItem(
          icon: AppIcons.briefcase,
          label: l10n.taskAllPorts,
          active: _filter.portId == null,
          onTap: () => update(() => _filter = _filter.copyWith(clearPort: true)),
        ),
        for (final port in ports)
          _SideItem(
            leading: PortLogo(name: port.value, id: port.key, size: 24),
            label: port.value,
            active: _filter.portId == port.key,
            onTap: () => update(() => _filter = _filter.portId == port.key ? _filter.copyWith(clearPort: true) : _filter.copyWith(portId: port.key)),
          ),
      ],
      if (tasks.isNotEmpty) ...[
        const SizedBox(height: 16),
        SectionLabel(l10n.taskFilters),
        const SizedBox(height: 6),
        _SideItem(
          leading: const PriorityMark(priority: TaskPriority.high, size: 18),
          label: l10n.taskFilterHigh,
          active: _filter.highOnly,
          onTap: () => update(() => _filter = _filter.copyWith(highOnly: !_filter.highOnly)),
        ),
      ],
    ];
  }

  String _tabLabel(AppLocalizations l10n, MyTab tab) => switch (tab) {
    MyTab.active => l10n.taskTabActive,
    MyTab.doing => l10n.taskTabDoing,
    MyTab.done => l10n.taskTabDone,
    MyTab.all => l10n.commonAll2,
  };

  Widget _quickField() =>
      TaskQuickAdd(api: widget.api, ports: _writable, portId: _quickPort, onPort: (id) => setState(() => _quickPort = id), onCreated: _quickCreated);

  Widget _list({bool split = false}) => LayoutBuilder(builder: (context, box) => _listOf(box.maxWidth, split));

  Widget _listOf(double width, bool split) {
    final l10n = context.l10n;
    final tasks = _tasks;
    final shown = applyFilter(inTab(tasks, _tab), _filter);
    final groups = groupByStatus(shown, _tab);
    final table = context.boardWide && width >= _tableWidth;
    final columns = table ? taskBoardColumns(l10n) : const <BoardColumn>[];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        _RunningTimers(me: _me, busy: _timerBusy, onPause: _pauseEntry, onOpen: _openEntry),
        if (_writable.isNotEmpty && _tab != MyTab.done) ...[_quickField(), const SizedBox(height: 14)],
        if (groups.isEmpty)
          EmptyState(
            icon: AppIcons.checkCircle,
            title: l10n.taskEmptyTitle,
            hint: _filtered
                ? l10n.taskEmptyFiltered
                : tasks.isNotEmpty
                ? l10n.taskEmptyCalm
                : (_teamScope ? l10n.taskEmptyTeam : l10n.taskEmptyMine),
          ),
        if (groups.isEmpty && _filtered)
          Center(
            child: AppButton(label: l10n.taskClearFilters, onPressed: () => setState(() => _filter = const TaskFilter())),
          ),
        for (final g in groups) ...[
          BoardGroup(
            title: _tab == MyTab.done ? l10n.taskTabDone : l10n.groupLabel(g.group),
            color: taskGroupColor(g.group),
            count: g.tasks.length,
            collapsed: _collapsed.contains(g.group),
            onToggle: () => setState(() => _collapsed.contains(g.group) ? _collapsed.remove(g.group) : _collapsed.add(g.group)),
            columns: columns,
            nameLabel: l10n.commonTask,
            children: [
              for (final task in g.tasks)
                TaskRow(
                  task: task,
                  table: table,
                  selected: task.id == _openId,
                  portName: _portOf(task.portId)?.name,
                  onTap: () => _open(task),
                  action: _action(task),
                  onStatus: _canMove(task) ? () => _pickStatus(task) : null,
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        if (tasks.isNotEmpty && !split) _overview(pane: false),
      ],
    );
  }

  bool _canMove(TaskItem task) {
    final port = _portOf(task.portId);
    if (port == null || port.closed) return false;
    return task.movableBy(_me, manage: port.manage);
  }

  Future<void> _pickStatus(TaskItem task) async {
    final group = await pickTaskGroup(context, task.group, manage: _portOf(task.portId)?.manage ?? false);
    if (group == null || !mounted) return;
    final before = _all;
    _replace(task.withGroup(group));
    final ok = await runAction(context, () async => _replace(await widget.api.move(task.id, group)));
    if (!ok && mounted) setState(() => _all = before);
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap, this.leading});

  final String label;
  final bool active;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      selected: active,
      semanticLabel: label,
      builder: (context, s) {
        final fg = active ? c.accentSoft : (s.active ? c.text : c.textMuted);
        final density = ToolbarDensity.of(context);
        final chip = AnimatedContainer(
          duration: AppDurations.fast,
          height: density?.height ?? context.tap(36),
          padding: EdgeInsets.symmetric(horizontal: density == null ? 14 : 12),
          decoration: BoxDecoration(
            color: active ? c.accentTint : (s.active ? c.surface : Colors.transparent),
            borderRadius: AppRadius.all(density == null ? 18 : ToolbarDensity.radius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 6)],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(fontWeight: FontWeight.w500, color: fg, height: 1),
                ),
              ),
            ],
          ),
        );
        return density == null ? chip : TapArea(child: chip);
      },
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({this.icon, this.leading, required this.label, required this.active, required this.onTap});

  final AppIcons? icon;
  final Widget? leading;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, s) => AnimatedContainer(
        duration: AppDurations.fast,
        height: 44,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: active ? c.accentTint : (s.active ? c.surface2 : Colors.transparent), borderRadius: AppRadius.all(AppRadius.md)),
        child: Row(
          children: [
            leading ?? AppIcon(icon!, size: 18, color: active ? c.link : c.textMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: active ? c.link : c.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _timerLong = Duration(hours: 8);

class _RunningTimers extends StatelessWidget {
  const _RunningTimers({required this.me, required this.busy, required this.onPause, required this.onOpen});

  final int me;
  final int? busy;
  final ValueChanged<TimerEntry> onPause;
  final ValueChanged<TimerEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<TimerEntry>>(
      valueListenable: AppServicesScope.of(context).runningTimers,
      builder: (context, running, _) {
        if (running.isEmpty) return const SizedBox.shrink();
        final mine = [
          for (final e in running)
            if (e.user.id == me) e,
        ];
        final team = [
          for (final e in running)
            if (e.user.id != me) e,
        ];
        return LiveClock(
          builder: (context, now) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mine.isNotEmpty)
                  _MyTimer(entry: mine.first, now: now, busy: busy == mine.first.taskId, onPause: () => onPause(mine.first), onOpen: () => onOpen(mine.first)),
                if (mine.isNotEmpty && team.isNotEmpty) const SizedBox(height: 12),
                if (team.isNotEmpty) _TeamTimers(entries: team, now: now, onOpen: onOpen),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MyTimer extends StatelessWidget {
  const _MyTimer({required this.entry, required this.now, required this.busy, required this.onPause, required this.onOpen});

  final TimerEntry entry;
  final DateTime now;
  final bool busy;
  final VoidCallback onPause;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final seconds = entry.liveSeconds(now);
    final long = seconds >= _timerLong.inSeconds;
    final tone = long ? c.dangerText : c.accentSoft;
    return Pressable(
      onTap: onOpen,
      semanticLabel: '${entry.taskKey} ${entry.taskTitle}',
      builder: (context, s) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: long ? c.dangerTint : c.accentTint,
          borderRadius: AppRadius.all(AppRadius.lg),
          border: Border.all(color: tone),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    long ? l10n.taskTimerLong : l10n.taskTimerRunning,
                    style: AppText.small.copyWith(color: tone, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.taskTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyLg.copyWith(color: c.textStrong, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${entry.taskKey} · ${entry.portName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stopwatchLabel(seconds),
                    style: AppText.h3.copyWith(color: long ? c.dangerText : c.textStrong, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AppButton.primary(label: l10n.taskPause, icon: AppIcons.pause, loading: busy, onPressed: busy ? null : onPause),
          ],
        ),
      ),
    );
  }
}

class _TeamTimers extends StatelessWidget {
  const _TeamTimers({required this.entries, required this.now, required this.onOpen});

  final List<TimerEntry> entries;
  final DateTime now;
  final ValueChanged<TimerEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.lg),
        border: Border.all(color: c.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SectionLabel(context.l10n.taskTeamWorking),
              const SizedBox(width: 6),
              Text(
                '${entries.length}',
                style: AppText.small.copyWith(color: c.accentSoft, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          for (final e in entries)
            Pressable(
              onTap: () => onOpen(e),
              semanticLabel: '${e.user.name} ${e.taskKey} ${e.taskTitle}',
              builder: (context, s) {
                final seconds = e.liveSeconds(now);
                final long = seconds >= _timerLong.inSeconds;
                return ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    children: [
                      UserAvatar(name: e.user.name, photo: e.user.photo, size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.user.name,
                              style: AppText.body.copyWith(color: c.textStrong, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${e.taskKey} ${e.taskTitle} · ${e.portName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.small.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stopwatchLabel(seconds),
                        style: AppText.body.copyWith(
                          color: long ? c.dangerText : c.accentSoft,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
