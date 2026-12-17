import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/shell/toolbar_scope.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/side_pane.dart';
import '../../../l10n/l10n.dart';
import '../application/task_order.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'board_card.dart';
import 'pick_sheet.dart';
import 'port_board.dart';
import 'task_detail.dart';
import 'task_editor.dart';
import 'task_labels.dart';
import 'task_marks.dart';
import 'task_overview.dart';
import 'task_quick_add.dart';
import 'task_row.dart';

class _PortData {
  const _PortData(this.port, this.tasks);

  final PortRef port;
  final List<TaskItem> tasks;
}

class PortTasksTab extends StatefulWidget {
  const PortTasksTab({super.key, required this.portUid, required this.readOnly, this.view = PortTaskView.table, this.info, this.issue, this.leading});

  final String portUid;
  final bool readOnly;
  final PortTaskView view;
  final Widget? info;
  final String? issue;
  final Widget? leading;

  @override
  State<PortTasksTab> createState() => _PortTasksTabState();
}

class _PortTasksTabState extends State<PortTasksTab> {
  late final AppServices _services = AppServicesScope.of(context);
  late final TasksApi _api = TasksApi(_services.api);
  late final Stream<int?> _changes = _services.portChangesOf(() => _portId);
  int? _portId;

  Future<_PortData> _load() async {
    final port = await _api.port(widget.portUid);
    _portId = port.id;
    return _PortData(port, await _api.tasks(port: port.id));
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<_PortData>(
      load: _load,
      reloadKey: widget.portUid,
      refresh: _changes,
      builder: (context, data, reload) => _PortTasksContent(
        api: _api,
        data: data,
        readOnly: widget.readOnly,
        view: widget.view,
        info: widget.info,
        issue: widget.issue,
        leading: widget.leading,
      ),
    );
  }
}

enum PortTaskView { table, board, backlog }

const _unassigned = -1;

class _PortTasksContent extends StatefulWidget {
  const _PortTasksContent({required this.api, required this.data, required this.readOnly, required this.view, this.info, this.issue, this.leading});

  final TasksApi api;
  final _PortData data;
  final bool readOnly;
  final PortTaskView view;
  final Widget? info;
  final String? issue;
  final Widget? leading;

  @override
  State<_PortTasksContent> createState() => _PortTasksContentState();
}

class _PortTasksContentState extends State<_PortTasksContent> {
  late List<TaskItem> _tasks = widget.data.tasks;
  int? _movingId;
  final Set<TaskGroup> _collapsed = {TaskGroup.done};
  int? _member;
  String _query = '';
  int? _openId;

  PortRef get _port => widget.data.port;
  bool get _writable => !widget.readOnly && !_port.closed;
  bool get _manage => _writable && _port.manage;
  int get _me => AppServicesScope.of(context).auth.account?.id ?? 0;

  @override
  void initState() {
    super.initState();
    final key = widget.issue?.trim().toUpperCase();
    if (key == null || key.isEmpty) return;
    final task = _tasks.where((t) => t.key.toUpperCase() == key).firstOrNull;
    if (task != null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _open(task) : null);
  }

  @override
  void didUpdateWidget(_PortTasksContent old) {
    super.didUpdateWidget(old);
    if (!identical(old.data, widget.data)) _tasks = widget.data.tasks;
    if (old.view != widget.view && !_docked) _openId = null;
  }

  bool get _filtering => _member != null || _query.isNotEmpty;

  bool _matches(TaskItem t) {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty && !t.title.toLowerCase().contains(q) && !t.key.toLowerCase().contains(q)) return false;
    return switch (_member) {
      null => true,
      _unassigned => t.assignees.isEmpty,
      final id => t.isAssignedTo(id),
    };
  }

  List<TaskItem> get _board => [
    for (final t in _tasks)
      if (!t.backlog) t,
  ];
  List<TaskItem> get _backlog => [
    for (final t in _tasks)
      if (t.backlog && _matches(t)) t,
  ]..sort(_byPriority);

  static int _byPriority(TaskItem a, TaskItem b) {
    final p = a.priority.index - b.priority.index;
    return p != 0 ? p : (a.order - b.order != 0 ? a.order - b.order : a.id - b.id);
  }

  static int _byOrder(TaskItem a, TaskItem b) {
    final o = a.order - b.order;
    return o != 0 ? o : _byPriority(a, b);
  }

  List<TaskItem> _in(TaskGroup g) => [
    for (final t in _board)
      if (t.group == g) t,
  ]..sort(_byOrder);

  List<TaskItem> _shown(TaskGroup g) => [
    for (final t in _in(g))
      if (_matches(t)) t,
  ];

  bool _canMove(TaskItem t) => _writable && t.movableBy(_me, manage: _port.manage);

  void _put(TaskItem updated) {
    setState(() {
      final i = _tasks.indexWhere((t) => t.id == updated.id);
      _tasks = i >= 0 ? ([..._tasks]..[i] = updated) : [..._tasks, updated];
    });
  }

  void _drop(int id) => setState(
    () => _tasks = [
      for (final t in _tasks)
        if (t.id != id) t,
    ],
  );

  Future<void> _move(TaskItem task, TaskGroup group) async {
    if (task.group == group || _movingId != null) return;
    final before = _tasks;
    _put(task.withGroup(group));
    _movingId = task.id;
    final ok = await runAction(context, () async => _put(await widget.api.move(task.id, group)));
    _movingId = null;
    if (!ok && mounted) setState(() => _tasks = before);
  }

  Future<void> _place(TaskItem task, TaskGroup group, int index) async {
    final column = _in(group);
    final rest = [
      for (final t in column)
        if (t.id != task.id) t,
    ];
    final same = task.group == group;
    if (same && !_port.manage) return;
    if (same && column.indexWhere((t) => t.id == task.id) == index) return;
    final orders = _port.manage ? placeTask([...rest, task], task.id, index) : const <int, int>{};
    final before = _tasks;
    setState(() {
      _tasks = [
        for (final t in _tasks)
          switch (t.id) {
            final id when id == task.id => (orders[id] == null ? t : t.withOrder(orders[id]!)).withGroup(group),
            final id when orders[id] != null => t.withOrder(orders[id]!),
            _ => t,
          },
      ];
    });
    final ok = await runAction(context, () async {
      final updated = await Future.wait([
        widget.api.update(task.id, {'group': group.name, 'order': ?orders[task.id]}),
        for (final entry in orders.entries)
          if (entry.key != task.id) widget.api.update(entry.key, {'order': entry.value}),
      ]);
      if (mounted) updated.forEach(_put);
    });
    if (!ok && mounted) setState(() => _tasks = before);
  }

  Future<void> _sortByPriority(TaskGroup group) async {
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.taskSortConfirmTitle,
      message: l10n.taskSortConfirmText,
      confirmText: l10n.taskSort,
      cancelText: l10n.cancel,
    );
    if (!ok || !mounted) return;
    await runAction(context, () async {
      final orders = await widget.api.sortByPriority(_port.id, group);
      if (!mounted) return;
      setState(() {
        _tasks = [
          for (final t in _tasks)
            if (orders[t.id] case final int order) t.withOrder(order) else t,
        ];
      });
    }, success: l10n.taskSorted);
  }

  void _pauseOthers(int keep) {
    final now = DateTime.now();
    setState(() => _tasks = [for (final t in _tasks) t.id != keep && t.running ? t.paused(now) : t]);
  }

  Future<void> _toBoard(TaskItem task) async {
    final before = _tasks;
    _put(task.withBacklog(false));
    final ok = await runAction(context, () async => _put(await widget.api.setBacklog(task.id, false)), success: context.l10n.taskMovedToBoard(task.key));
    if (!ok && mounted) setState(() => _tasks = before);
  }

  Future<void> _create() async {
    final created = await showTaskEditor(
      context,
      api: widget.api,
      ports: [_port],
      meId: _me,
      portId: _port.id,
      backlog: widget.view == PortTaskView.backlog,
      lockPort: true,
    );
    if (created != null && mounted) _put(created);
  }

  TaskItem? get _opened => _openId == null ? null : _tasks.where((t) => t.id == _openId).firstOrNull;

  double _listWidth = 0;

  bool get _split => context.boardWide && MediaQuery.sizeOf(context).width >= sidePaneSplitWidth;

  bool get _docked => _split && widget.view != PortTaskView.board;

  Widget _overview({required bool tip}) => TaskOverview(tasks: _board, team: true, extra: widget.info, tip: tip ? context.l10n.taskSelectHint : null);

  bool get _table => context.boardWide && _listWidth >= 900;

  List<TaskItem> get _visible => switch (widget.view) {
    PortTaskView.backlog => _backlog,
    PortTaskView.board => [for (final g in TaskGroup.values) ..._shown(g)],
    PortTaskView.table => [
      for (final g in TaskGroup.values)
        if (!_collapsed.contains(g)) ..._shown(g),
    ],
  };

  void _step(int delta) {
    final list = _visible;
    final i = list.indexWhere((t) => t.id == _openId);
    final next = i + delta;
    if (i < 0 || next < 0 || next >= list.length) return;
    setState(() => _openId = list[next].id);
  }

  Widget? _panel() {
    final task = _opened;
    if (task == null) return null;
    return TaskDetail(
      key: ValueKey(task.id),
      api: widget.api,
      task: task,
      port: _port,
      meId: _me,
      onChanged: _put,
      onDeleted: () => _drop(task.id),
      onTimerStarted: () => _pauseOthers(task.id),
      onClose: () => setState(() => _openId = null),
    );
  }

  void _open(TaskItem task) {
    if (_docked) {
      setState(() => _openId = task.id);
      return;
    }
    showTaskDetail(
      context,
      api: widget.api,
      task: task,
      port: _port,
      meId: _me,
      onChanged: _put,
      onDeleted: () => _drop(task.id),
      onTimerStarted: () => _pauseOthers(task.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SidePaneHost(
      store: AppServicesScope.of(context).storage,
      panel: _panel(),
      panelKey: _openId,
      idle: _docked ? SidePane(child: _overview(tip: true)) : null,
      onClose: () => setState(() => _openId = null),
      onStep: _step,
      child: LayoutBuilder(
        builder: (context, box) {
          _listWidth = box.maxWidth;
          return _main(context);
        },
      ),
    );
  }

  Widget _main(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final open = _board.where((t) => !t.done).length;
    final done = _board.where((t) => t.done).length;

    final wide = context.boardWide && _listWidth >= 980;
    final search = AppTextField(icon: AppIcons.search, hint: l10n.search, onChanged: (v) => setState(() => _query = v));
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolbarScope(
            padding: EdgeInsets.zero,
            child: Row(
              children: [
                if (widget.leading case final leading?) ...[leading, const SizedBox(width: 10)],
                if (wide) SizedBox(width: 240, child: search) else Expanded(child: search),
                const SizedBox(width: 8),
                _MemberFilter(team: _port.team, value: _member, onChanged: (v) => setState(() => _member = v)),
                if (wide) ...[
                  const Spacer(),
                  const SizedBox(width: 12),
                  Text(l10n.taskBoardSummary('$done', '$open'), style: AppText.caption.copyWith(color: c.textMuted)),
                  const SizedBox(width: 12),
                ],
                if (_manage)
                  wide
                      ? AppButton.primary(label: l10n.commonNewTask, icon: AppIcons.plus, onPressed: _create)
                      : AppIconButton(icon: AppIcons.plus, label: l10n.commonNewTask, color: c.link, onPressed: _create),
              ],
            ),
          ),
          if (!_writable) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.md)),
              child: Row(
                children: [
                  AppIcon(AppIcons.lock, size: 14, strokeWidth: 1.9, color: c.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.taskPortClosedNote, style: AppText.caption.copyWith(color: c.textSecondary)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(
          child: widget.view == PortTaskView.board
              ? PortBoard(
                  tasksIn: _shown,
                  canMove: _canMove,
                  canReorder: _port.manage && !_filtering,
                  manage: _port.manage,
                  onOpen: _open,
                  onMove: _move,
                  onPlace: _filtering ? (task, group, _) => _move(task, group) : _place,
                  onSort: _manage ? _sortByPriority : null,
                  emptyText: (group) => _emptyBoard(l10n, group),
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  children: [
                    if (_manage) ...[
                      TaskQuickAdd(api: widget.api, ports: [_port], portId: _port.id, backlog: widget.view != PortTaskView.table, onCreated: _put),
                      const SizedBox(height: 14),
                    ],
                    if (widget.view == PortTaskView.table) _tableView(context) else _backlogView(context),
                    if (!_split && _board.isNotEmpty) ...[const SizedBox(height: 16), PaneCard(child: _overview(tip: false))],
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _pickGroup(TaskItem task) async {
    final group = await pickTaskGroup(context, task.group, manage: _port.manage);
    if (group != null && mounted) await _move(task, group);
  }

  Widget _tableView(BuildContext context) {
    final l10n = context.l10n;
    final columns = _table ? taskBoardColumns(l10n, showAction: false) : const <BoardColumn>[];
    if (_board.isEmpty) return EmptyState(icon: AppIcons.checkCircle, title: _emptyBoard(l10n, TaskGroup.todo));
    if (_filtering && !TaskGroup.values.any((g) => _shown(g).isNotEmpty)) {
      return EmptyState(icon: AppIcons.users, title: l10n.taskEmptyFiltered);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in TaskGroup.values)
          if (_shown(group).isNotEmpty) ...[
            BoardGroup(
              title: l10n.groupLabel(group),
              icon: groupIcon(group),
              color: taskGroupColor(group),
              count: _shown(group).length,
              collapsed: _collapsed.contains(group),
              onToggle: () => setState(() => _collapsed.contains(group) ? _collapsed.remove(group) : _collapsed.add(group)),
              columns: columns,
              nameLabel: l10n.commonTask,
              action: _manage && _shown(group).length > 1 ? SortByPriorityButton(label: context.boardWide, onPressed: () => _sortByPriority(group)) : null,
              children: [if (_manage && !_filtering && _shown(group).length > 1) _reorderable(group) else for (final task in _shown(group)) _row(task)],
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }

  Widget _row(TaskItem task, {Widget? handle}) => TaskRow(
    task: task,
    table: _table,
    showAction: false,
    selected: task.id == _openId,
    handle: handle,
    onTap: () => _open(task),
    onStatus: _canMove(task) ? () => _pickGroup(task) : null,
  );

  Widget _reorderable(TaskGroup group) {
    final tasks = _shown(group);
    final c = context.colors;
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: tasks.length,
      proxyDecorator: (child, _, _) => Material(color: c.surface, elevation: 6, shadowColor: Colors.black26, child: child),
      onReorderItem: (from, to) => _place(tasks[from], group, to),
      itemBuilder: (context, i) => KeyedSubtree(
        key: ValueKey(tasks[i].id),
        child: _row(
          tasks[i],
          handle: ReorderableDragStartListener(
            index: i,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: Tooltip(
                message: context.l10n.taskDragToReorder(tasks[i].key),
                child: SizedBox(
                  width: 28,
                  height: 44,
                  child: Center(child: AppIcon(AppIcons.gripVertical, size: 16, color: c.textFaint)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _emptyBoard(AppLocalizations l10n, TaskGroup g) => switch (g) {
    TaskGroup.todo => l10n.taskEmptyTodo,
    TaskGroup.progress => l10n.taskEmptyProgress,
    TaskGroup.review => l10n.taskEmptyReview,
    TaskGroup.done => l10n.taskEmptyDone,
  };

  Widget _backlogView(BuildContext context) {
    final l10n = context.l10n;
    final tasks = _backlog;
    if (tasks.isEmpty) return EmptyState(icon: AppIcons.list, title: l10n.taskBacklogEmpty);
    return RowGroup(
      children: [
        for (var i = 0; i < tasks.length; i++)
          TaskRow(
            task: tasks[i],
            selected: tasks[i].id == _openId,
            showStatus: false,
            onTap: () => _open(tasks[i]),
            action: _manage ? AppIconButton(icon: AppIcons.arrowRight, label: l10n.taskMoveToBoard, onPressed: () => _toBoard(tasks[i])) : null,
          ),
      ],
    );
  }
}

class _MemberFilter extends StatelessWidget {
  const _MemberFilter({required this.team, required this.value, required this.onChanged});

  final List<TeamMember> team;
  final int? value;
  final ValueChanged<int?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await pickOne<int>(
      context,
      title: l10n.commonMembers,
      selected: value ?? 0,
      options: [
        PickOption(value: 0, label: l10n.commonAll),
        PickOption(value: _unassigned, label: l10n.taskUnassigned),
        for (final m in team)
          PickOption(
            value: m.user.id,
            label: m.user.name,
            hint: m.title.isEmpty ? null : m.title,
            leading: UserAvatar(name: m.user.name, photo: m.user.photo, size: 28),
          ),
      ],
    );
    if (picked != null) onChanged(picked == 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final person = [
      for (final m in team)
        if (m.user.id == value) m.user,
    ].firstOrNull;
    final label = switch (value) {
      null => l10n.commonMembers,
      _unassigned => l10n.taskUnassigned,
      _ => person?.name ?? l10n.commonMembers,
    };
    final active = value != null;
    final compact = !context.boardWide;
    return SelectButton(
      label: label,
      active: active,
      iconOnly: compact && !active,
      maxLabelWidth: compact ? 96 : 180,
      leading: person != null
          ? UserAvatar(name: person.name, photo: person.photo, size: 26)
          : AppIcon(AppIcons.users, size: 17, strokeWidth: 1.9, color: active ? c.link : c.textMuted),
      onTap: () => _pick(context),
    );
  }
}
