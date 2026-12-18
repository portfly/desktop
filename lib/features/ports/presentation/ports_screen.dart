import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../app/shell/toolbar_scope.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/refresh_on_show.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/side_pane.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/l10n.dart';
import '../../tasks/application/task_dates.dart';
import '../../tasks/data/task_models.dart';
import '../../tasks/data/tasks_api.dart';
import '../data/money_text.dart';
import '../data/port_models.dart';
import '../data/ports_api.dart';
import 'create_port_screen.dart';
import 'widgets/port_labels.dart';
import 'widgets/port_layout.dart';
import 'widgets/port_status.dart';
import 'widgets/ports_overview.dart';

const _cellStatus = 150.0;
const _cellTeam = 120.0;
const _cellProgress = 170.0;
const _cellPrice = 120.0;
const _cellDue = 130.0;
const _cellTasks = 110.0;
const _cellStatusCompact = 96.0;
const _allColumnsWidth = 1180.0;
const _statusFilterWidth = 900.0;

class PortsScreen extends StatefulWidget {
  const PortsScreen({super.key});

  @override
  State<PortsScreen> createState() => _PortsScreenState();
}

class _PortsScreenState extends State<PortsScreen> {
  final _search = TextEditingController();
  late final AppServices _services = AppServicesScope.of(context);
  late final PortsApi _api = PortsApi(_services.api);
  Timer? _debounce;
  String _role = 'team';
  String _status = '';
  List<Port> _items = const [];
  List<PortMember> _invitations = const [];
  final Set<String> _collapsed = {'done'};
  int _page = 0;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  int _generation = 0;
  String? _selected;
  (String, DateTime)? _lastTap;
  List<TaskItem>? _myTasks;
  bool _myTasksLoading = false;
  StreamSubscription<int?>? _portChanges;

  @override
  void initState() {
    super.initState();
    _portChanges = _services.portChanges.listen((_) => _onChanged());
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services.portsChanged.removeListener(_onChanged);
    _services.portsChanged.addListener(_onChanged);
  }

  void _onChanged() {
    _myTasks = null;
    _load();
  }

  @override
  void dispose() {
    _services.portsChanged.removeListener(_onChanged);
    _portChanges?.cancel();
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<List<PortMember>> _loadInvitations() async {
    final me = _services.auth.account?.id;
    if (me == null) return const [];
    try {
      return await _api.invitations(me);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _load({bool more = false}) async {
    final generation = ++_generation;
    final page = more ? _page + 1 : 1;
    setState(() {
      if (more) {
        _loadingMore = true;
      } else if (_items.isEmpty) {
        _loading = true;
      }
    });
    try {
      final list = _api.list(role: _role, status: _status.isEmpty ? null : _status, search: _search.text.trim(), page: page);
      final invitations = more ? Future.value(_invitations) : _loadInvitations();
      final res = await list;
      final invited = await invitations;
      if (!mounted || generation != _generation) return;
      setState(() {
        _items = more ? [..._items, ...res.items] : res.items;
        _invitations = invited;
        _page = page;
        _hasMore = res.hasMore;
        _error = null;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _restart() {
    setState(() => _items = const []);
    _load();
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _restart);
  }

  Future<void> _open(Port port) async {
    await context.push(AppRoutes.port(port.uid));
    if (mounted) _load();
  }

  bool get _split => context.boardWide && MediaQuery.sizeOf(context).width >= sidePaneSplitWidth;

  Port? get _selectedPort => _selected == null ? null : _items.where((p) => p.uid == _selected).firstOrNull;

  void _tap(Port port) {
    final now = DateTime.now();
    final twice = _lastTap?.$1 == port.uid && now.difference(_lastTap!.$2) <= kDoubleTapTimeout;
    _lastTap = (port.uid, now);
    if (!_split || twice) {
      _lastTap = null;
      _open(port);
      return;
    }
    setState(() => _selected = _selected == port.uid ? null : port.uid);
  }

  void _step(int delta) {
    final i = _items.indexWhere((p) => p.uid == _selected);
    final next = i + delta;
    if (i < 0 || next < 0 || next >= _items.length) return;
    setState(() => _selected = _items[next].uid);
  }

  Future<void> _loadMyTasks() async {
    if (_myTasksLoading) return;
    final me = _services.auth.account?.id;
    if (me == null) {
      _myTasks = const [];
      return;
    }
    _myTasksLoading = true;
    try {
      final tasks = await TasksApi(_services.api).tasks(status: 'task', assignee: me);
      if (!mounted) return;
      setState(
        () => _myTasks = [
          for (final t in tasks)
            if (!t.done) t,
        ],
      );
    } catch (_) {
      if (mounted) setState(() => _myTasks = const []);
    } finally {
      _myTasksLoading = false;
    }
  }

  Widget? _summary() {
    final port = _selectedPort;
    if (port == null) return null;
    return PortSummary(port: port, onClose: () => setState(() => _selected = null), onOpen: () => _open(port));
  }

  Widget _overview() {
    if (_myTasks == null) _loadMyTasks();
    return PortsOverview(
      ports: _items,
      myTasks: _myTasks,
      onSelect: (port) => setState(() => _selected = port.uid),
      onOpenTask: (task) => context.push(Uri(path: AppRoutes.port(task.portUid), queryParameters: {'task': task.key}).toString()),
    );
  }

  Future<void> _answer(PortMember invitation, bool accept) async {
    final l10n = context.l10n;
    final ok = await runAction(context, () => _api.answerInvitation(invitation.id, accept), success: accept ? l10n.portInvitationAccepted : null);
    if (ok && mounted) _load();
  }

  void _toggle(String status) => setState(() => _collapsed.contains(status) ? _collapsed.remove(status) : _collapsed.add(status));

  Future<void> _changeStatus(Port port) async {
    final status = await pickPortStatus(context, port.status);
    if (status == null || status == port.status || !mounted) return;
    final before = _items;
    _replace(Port({...port.json, 'status': status}));
    final ok = await runAction(context, () async => _replace(await _api.update(port.uid, {'status': status})));
    if (!ok && mounted) setState(() => _items = before);
  }

  void _replace(Port port) => setState(() => _items = [for (final p in _items) p.uid == port.uid ? port : p]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = context.boardWide && MediaQuery.sizeOf(context).width >= _statusFilterWidth;
    final compact = context.screenSize.isCompact;
    final search = AppTextField(
      controller: _search,
      icon: AppIcons.search,
      hint: l10n.portsSearchHint,
      onChanged: _onSearch,
      textInputAction: TextInputAction.search,
    );
    final roles = SegmentedControl<String>(
      expand: compact,
      options: [
        ChoiceOption(value: 'team', label: l10n.commonAll),
        ChoiceOption(value: 'owner', label: l10n.portsRoleOwner),
        ChoiceOption(value: 'member', label: l10n.portsRoleMember),
      ],
      value: _role,
      onChanged: (v) {
        _role = v;
        _restart();
      },
    );
    final filter = ChipGroup<String>(
      scrollable: true,
      options: [
        ChoiceOption(value: '', label: l10n.commonAll),
        for (final s in portStatuses) ChoiceOption(value: s, label: portStatusLabel(l10n, s)),
      ],
      value: _status,
      onChanged: (v) {
        _status = v;
        _collapsed.remove(v);
        _restart();
      },
    );
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [search, const SizedBox(height: 8), roles]),
          )
        else
          ToolbarScope(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (filters) SizedBox(width: _split ? 240 : 300, child: search) else Expanded(child: search),
                const SizedBox(width: 12),
                roles,
                if (filters) ...[const SizedBox(width: 12), Expanded(child: filter)],
                const SizedBox(width: 12),
                AppButton.primary(label: l10n.commonNewPort, icon: AppIcons.plus, onPressed: () => openCreatePort(context)),
              ],
            ),
          ),
        Expanded(child: _body(l10n)),
      ],
    );
    final summary = _split ? _summary() : null;
    return RefreshOnShow(
      changes: _services.localWrites,
      onShow: _onChanged,
      child: AppScaffold(
        title: l10n.navPorts,
        body: _split
            ? SidePaneHost(
                store: _services.storage,
                panel: summary,
                panelKey: _selected,
                idle: summary == null ? _overview() : null,
                onClose: () => setState(() => _selected = null),
                onStep: _step,
                child: main,
              )
            : main,
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading) return const BoardSkeleton();
    if (_error != null && _items.isEmpty) {
      return Center(
        child: ErrorState(error: _error, onRetry: _restart),
      );
    }
    if (_items.isEmpty && _invitations.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EmptyState(icon: AppIcons.briefcase, title: l10n.portsEmptyTitle, hint: l10n.portsEmptyHint),
              AppButton.primary(label: l10n.commonNewPort, icon: AppIcons.plus, onPressed: () => openCreatePort(context)),
            ],
          ),
        ),
      );
    }
    return LayoutBuilder(builder: (context, box) => _list(l10n, _columns(l10n, box.maxWidth)));
  }

  Widget _list(AppLocalizations l10n, List<BoardColumn> columns) {
    return RefreshIndicator(
      color: context.colors.accent,
      onRefresh: () => _load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
        children: [
          for (final invitation in _invitations) _InvitationBanner(invitation: invitation, onAnswer: (accept) => _answer(invitation, accept)),
          for (final status in portStatuses)
            if (_items.any((p) => p.status == status)) _group(l10n, status, columns),
          if (_hasMore)
            Center(
              child: AppButton(label: l10n.showMore, loading: _loadingMore, onPressed: () => _load(more: true)),
            ),
        ],
      ),
    );
  }

  List<BoardColumn> _columns(AppLocalizations l10n, double width) {
    if (!context.boardWide) return const [];
    final all = width >= _allColumnsWidth;
    return [
      BoardColumn(l10n.commonStatus, _cellStatus),
      BoardColumn(l10n.commonTeam, _cellTeam),
      BoardColumn(l10n.commonProgress, _cellProgress),
      if (all) BoardColumn(l10n.portPrice, _cellPrice),
      BoardColumn(l10n.commonDueDate2, _cellDue),
      if (all) BoardColumn(l10n.navTasks, _cellTasks),
    ];
  }

  Widget _group(AppLocalizations l10n, String status, List<BoardColumn> columns) {
    final ports = [
      for (final p in _items)
        if (p.status == status) p,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: BoardGroup(
        title: portStatusLabel(l10n, status),
        color: portStatusColor(status),
        count: ports.length,
        collapsed: _collapsed.contains(status),
        onToggle: () => _toggle(status),
        columns: columns,
        nameLabel: l10n.portName,
        children: [for (final port in ports) _row(l10n, port, columns)],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, Port port, List<BoardColumn> columns) {
    final c = context.colors;
    final color = portStatusColor(port.status);
    final due = port.deadlineDate;
    final statusCell = StatusCell(
      label: portStatusLabel(l10n, port.status),
      color: color,
      tooltip: l10n.commonStatus,
      onTap: port.isOwner && !port.isClosed ? () => _changeStatus(port) : null,
      pill: columns.isEmpty,
    );
    final today = dayOf(DateTime.now());
    final late = due != null && !port.isClosed && dayOf(due.toLocal()).isBefore(today);
    if (columns.isEmpty) {
      return BoardRow(
        color: color,
        minHeight: 72,
        semanticLabel: port.name,
        onTap: () => _open(port),
        title: _CompactName(port: port),
        cells: [(_cellStatusCompact, statusCell)],
      );
    }
    final all = columns.length > 4;
    return BoardRow(
      color: color,
      selected: port.uid == _selected,
      semanticLabel: port.name,
      onTap: () => _tap(port),
      title: Row(
        children: [
          PortLogo(name: port.name, id: port.id, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              port.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
            ),
          ),
        ],
      ),
      cells: [
        (_cellStatus, statusCell),
        (_cellTeam, Center(child: _AvatarStack(team: port.team))),
        (_cellProgress, _ProgressCell(percent: port.stats.percent)),
        if (all) (_cellPrice, BoardText(port.isPaid ? moneyText(port.budget, port.currency) : '–')),
        (_cellDue, BoardText(due == null ? '–' : context.formatDate(due), color: late ? c.dangerText : null, weight: late ? FontWeight.w600 : null)),
        if (all) (_cellTasks, BoardText(port.stats.open == 0 ? '–' : '${port.stats.open}', weight: FontWeight.w600)),
      ],
    );
  }
}

class _CompactName extends StatelessWidget {
  const _CompactName({required this.port});

  final Port port;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final due = port.deadlineDate;
    final stats = port.stats;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          port.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
        ),
        const SizedBox(height: 4),
        Text(
          [stats.open == 0 ? l10n.portNoOpenTasks : l10n.portOpenTasks(stats.open), if (due != null) context.formatDate(due)].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.small.copyWith(color: c.textDim),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: PortProgress(percent: stats.percent, height: 5)),
            const SizedBox(width: 8),
            Text(
              '${stats.percent}%',
              style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProgressCell extends StatelessWidget {
  const _ProgressCell({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        Expanded(
          child: PortProgress(percent: percent, height: 8, color: AppColors.statusGreen),
        ),
        const SizedBox(width: 8),
        Text(
          '$percent%',
          style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}

class _InvitationBanner extends StatelessWidget {
  const _InvitationBanner({required this.invitation, required this.onAnswer});

  final PortMember invitation;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.portInvitedTo(invitation.portName),
          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
        ),
        if (invitation.title.isNotEmpty) Text(invitation.title, style: AppText.small.copyWith(color: c.textDim)),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(label: l10n.commonDecline, size: AppButtonSize.sm, onPressed: () => onAnswer(false)),
        const SizedBox(width: 8),
        AppButton.primary(label: l10n.commonAccept, size: AppButtonSize.sm, onPressed: () => onAnswer(true)),
      ],
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.md),
        border: Border.all(color: c.borderSoft),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 14, 14),
            child: MediaQuery.sizeOf(context).width >= kSheetBreakpoint
                ? Row(
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: 12),
                      actions,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      title,
                      const SizedBox(height: 10),
                      Align(alignment: AlignmentDirectional.centerEnd, child: actions),
                    ],
                  ),
          ),
          PositionedDirectional(start: 0, top: 0, bottom: 0, width: 4, child: ColoredBox(color: c.accent)),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.team});

  final List<PortTeamEntry> team;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = team.take(3).toList();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: shown.isEmpty ? 0 : 30.0 + (shown.length - 1) * 21,
          height: 30,
          child: Stack(
            children: [
              for (var i = 0; i < shown.length; i++)
                PositionedDirectional(
                  start: i * 21.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: c.surface, width: 1.5),
                    ),
                    child: UserAvatar(name: shown[i].user.name, photo: shown[i].user.photo, size: 30),
                  ),
                ),
            ],
          ),
        ),
        if (team.length > 3) ...[const SizedBox(width: 4), Text('+${team.length - 3}', style: AppText.small.copyWith(color: c.textDim))],
      ],
    );
  }
}
