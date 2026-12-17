import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../../tasks/application/task_dates.dart';
import '../../tasks/data/task_models.dart';
import '../../tasks/presentation/task_labels.dart';
import '../../tasks/presentation/task_marks.dart';
import '../../tasks/presentation/port_tasks_tab.dart';
import '../../tasks/presentation/port_timers_tab.dart';
import '../data/money_text.dart';
import '../data/port_models.dart';
import '../data/ports_api.dart';
import 'tabs/analytics_tab.dart';
import 'tabs/documents_tab.dart';
import 'tabs/hiring_tab.dart';
import 'tabs/members_tab.dart';
import 'tabs/settings_tab.dart';
import 'widgets/join_port_modal.dart';
import 'widgets/offer_modal.dart';
import 'widgets/port_info.dart';
import 'widgets/port_labels.dart';
import 'widgets/port_layout.dart';
import 'widgets/port_status.dart';
import 'widgets/port_tags.dart';

class PortScreen extends StatefulWidget {
  const PortScreen({super.key, required this.uid, this.tab, this.issue});

  final String uid;
  final String? tab;
  final String? issue;

  @override
  State<PortScreen> createState() => _PortScreenState();
}

class _PortScreenState extends State<PortScreen> {
  late final PortsApi _api = PortsApi(AppServicesScope.of(context).api);
  Port? _port;
  List<PublicTask> _publicTasks = const [];
  Object? _error;
  late String _tab = widget.tab ?? 'tasks';
  StreamSubscription<int?>? _portChanges;

  @override
  void initState() {
    super.initState();
    _portChanges = AppServicesScope.of(context).portChangesOf(() => _port?.id).listen((_) => _load());
    _load();
  }

  @override
  void dispose() {
    _portChanges?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final port = await _api.get(widget.uid);
      final publicTasks = port.isVisitor && port.visibility != 'private'
          ? await _api.publicTasks(port.uid).catchError((Object _) => <PublicTask>[])
          : const <PublicTask>[];
      if (!mounted) return;
      setState(() {
        _port = port;
        _publicTasks = publicTasks;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  static const _taskViews = {'tasks': PortTaskView.table, 'board': PortTaskView.board, 'backlog': PortTaskView.backlog};

  List<String> _tabsFor(Port port) => [
    'tasks',
    if (context.boardWide) 'board',
    if (port.canManage) 'backlog',
    'timers',
    'members',
    if (port.isOwner) 'hiring',
    'documents',
    if (port.isOwner) 'analytics',
    if (port.isOwner) 'settings',
  ];

  AppIcons _tabIcon(String tab) => switch (tab) {
    'tasks' => AppIcons.checkCircle,
    'board' => AppIcons.columns,
    'backlog' => AppIcons.list,
    'timers' => AppIcons.clock,
    'members' => AppIcons.users,
    'hiring' => AppIcons.userPlus,
    'documents' => AppIcons.folder,
    'analytics' => AppIcons.barChart,
    _ => AppIcons.settings,
  };

  Future<void> _changeStatus(Port port) async {
    final status = await pickPortStatus(context, port.status);
    if (status == null || status == port.status || !mounted) return;
    final services = AppServicesScope.of(context);
    final ok = await runAction(context, () async {
      final updated = await _api.update(port.uid, {'status': status});
      if (mounted) setState(() => _port = updated);
    });
    if (ok) services.portsChanged.value++;
  }

  String _tabLabel(AppLocalizations l10n, String tab) => switch (tab) {
    'tasks' => l10n.navTasks,
    'board' => l10n.taskViewBoard,
    'backlog' => l10n.commonBacklog,
    'timers' => l10n.portTabTimers,
    'members' => l10n.commonMembers,
    'hiring' => l10n.portTabHiring,
    'documents' => l10n.portTabDocuments,
    'settings' => l10n.navSettings,
    _ => l10n.commonAnalytics,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final port = _port;
    final actions = <Widget>[
      if (port != null && port.isTeam)
        AppIconButton(icon: AppIcons.message, label: l10n.portChat, onPressed: () => context.go('${AppRoutes.messages}?port=${port.uid}')),
    ];
    final inline = ShellScope.contains(context) && !context.screenSize.isCompact;
    final lead = inline ? _PortTitle(name: port?.name ?? '', onBack: _back) : null;
    final body = port == null
        ? (_error == null
              ? Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: context.colors.accent))
              : Center(
                  child: ErrorState(
                    error: _error,
                    onRetry: () {
                      setState(() => _error = null);
                      _load();
                    },
                  ),
                ))
        : port.isVisitor
        ? _VisitorView(port: port, tasks: _publicTasks, api: _api, onChanged: _load)
        : _teamView(context, port, lead: lead, actions: inline ? actions : const []);
    final bar = lead != null && (port == null || port.isVisitor);
    return AppScaffold(
      title: port?.name ?? '',
      actions: inline ? const [] : actions,
      body: bar
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeaderBar(leading: lead, actions: actions),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.ports);

  Widget _teamView(BuildContext context, Port port, {Widget? lead, List<Widget> actions = const []}) {
    final l10n = context.l10n;
    final tabs = _tabsFor(port);
    final current = tabs.contains(_tab) ? _tab : 'tasks';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PortHeader(port: port, leading: lead, actions: actions, onStatus: port.isOwner && !port.isClosed ? () => _changeStatus(port) : null),
        _ViewTabs(
          tabs: [for (final t in tabs) (t, _tabLabel(l10n, t), _tabIcon(t), _tabCount(port, t))],
          current: current,
          onChanged: (t) => setState(() => _tab = t),
        ),
        Expanded(
          child: KeyedSubtree(key: ValueKey(_taskViews.containsKey(current) ? 'tasks' : current), child: _tabBody(current, port)),
        ),
      ],
    );
  }

  int? _tabCount(Port port, String tab) => switch (tab) {
    'tasks' || 'board' => port.stats.open,
    'backlog' => port.stats.backlog,
    'members' => port.team.length,
    _ => null,
  };

  Widget _tabBody(String tab, Port port) => switch (tab) {
    'tasks' || 'board' || 'backlog' => PortTasksTab(
      portUid: port.uid,
      readOnly: port.isClosed,
      view: _taskViews[tab]!,
      issue: widget.issue,
      info: PortInfo(port: port, onTeam: () => setState(() => _tab = 'members')),
    ),
    'timers' => PortTimersTab(portUid: port.uid, readOnly: port.isClosed),
    'members' => MembersTab(port: port, api: _api, onChanged: _load),
    'hiring' => HiringTab(port: port, api: _api, onChanged: _load),
    'documents' => DocumentsTab(port: port, api: _api),
    'settings' => SettingsTab(port: port, api: _api, onChanged: _load),
    _ => AnalyticsTab(port: port, api: _api),
  };
}

class _ViewTabs extends StatelessWidget {
  const _ViewTabs({required this.tabs, required this.current, required this.onChanged});

  final List<(String, String, AppIcons, int?)> tabs;
  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.borderSoft)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            for (final (value, label, icon, count) in tabs)
              Pressable(
                onTap: () => onChanged(value),
                semanticLabel: label,
                builder: (context, _) {
                  final active = value == current;
                  return AnimatedContainer(
                    duration: AppDurations.fast,
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: active ? c.accent : Colors.transparent, width: 2.5)),
                    ),
                    child: Row(
                      children: [
                        AppIcon(icon, size: 17, color: active ? c.link : c.textMuted),
                        const SizedBox(width: 7),
                        Text(
                          label,
                          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: active ? c.link : c.textMuted),
                        ),
                        if (count != null) ...[const SizedBox(width: 6), CountBadge('$count')],
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _PortTitle extends StatelessWidget {
  const _PortTitle({required this.name, required this.onBack});

  final String name;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(icon: AppIcons.chevronLeft, label: context.l10n.back, onPressed: onBack),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.title.copyWith(color: c.textStrong),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({this.leading, this.actions = const [], this.child});

  final Widget? leading;
  final List<Widget> actions;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: leading == null ? 48 : 52,
      color: context.colors.surface,
      padding: EdgeInsetsDirectional.fromSTEB(leading == null ? 0 : 8, 0, actions.isEmpty ? 0 : 8, 0),
      child: Row(
        children: [
          ?leading,
          Expanded(child: child ?? const SizedBox.shrink()),
          ...actions,
        ],
      ),
    );
  }
}

class _PortHeader extends StatelessWidget {
  const _PortHeader({required this.port, required this.onStatus, this.leading, this.actions = const []});

  final Port port;
  final VoidCallback? onStatus;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final stats = port.stats;
    final due = port.deadlineDate;
    final late = due != null && !port.isClosed && dayOf(due.toLocal()).isBefore(dayOf(DateTime.now()));
    final meta = AppText.caption.copyWith(color: c.textMuted);
    Widget gap() => const SizedBox(width: 14);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeaderBar(
          leading: leading,
          actions: actions,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: leading == null ? 12 : 0),
            child: Row(
              children: [
                SizedBox(
                  height: 44,
                  child: StatusCell(
                    label: portStatusLabel(l10n, port.status),
                    color: portStatusColor(port.status),
                    tooltip: l10n.commonStatus,
                    onTap: onStatus,
                    pill: true,
                  ),
                ),
                gap(),
                SizedBox(
                  width: 120,
                  child: Row(
                    children: [
                      Expanded(child: PortProgress(percent: stats.percent)),
                      const SizedBox(width: 6),
                      Text(
                        '${stats.percent}%',
                        style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                if (due != null) ...[
                  gap(),
                  AppIcon(AppIcons.calendar, size: 15, color: late ? c.dangerText : c.textMuted),
                  const SizedBox(width: 5),
                  Text(
                    context.formatDate(due),
                    style: meta.copyWith(color: late ? c.dangerText : null, fontWeight: late ? FontWeight.w600 : null),
                  ),
                ],
                if (port.isPaid) ...[
                  gap(),
                  AppIcon(port.paymentVerified ? AppIcons.verified : AppIcons.dollar, size: 15, color: port.paymentVerified ? c.success : c.textMuted),
                  const SizedBox(width: 5),
                  Text(moneyText(port.budget, port.currency), style: meta),
                ],
              ],
            ),
          ),
        ),
        if (port.isClosed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: PortNote(icon: AppIcons.lock, text: l10n.portClosedNote),
          ),
      ],
    );
  }
}

class _VisitorView extends StatelessWidget {
  const _VisitorView({required this.port, required this.tasks, required this.api, required this.onChanged});

  final Port port;
  final List<PublicTask> tasks;
  final PortsApi api;
  final Future<void> Function() onChanged;

  Future<void> _answer(BuildContext context, bool accept) async {
    final id = port.membership;
    if (id == null) return;
    final ok = await runAction(context, () => api.answerInvitation(id, accept), success: accept ? context.l10n.portInvitationAccepted : null);
    if (ok) await onChanged();
  }

  Future<void> _join(BuildContext context) async {
    final sent = await showJoinPortModal(context, api: api, port: port);
    if (sent == true && context.mounted) {
      showToast(context, context.l10n.portRequestSent, tone: ToastTone.success);
      await onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final status = port.role;
    final statusText = switch (status) {
      'request' => l10n.portMyStatusRequest,
      'candidate' => l10n.portMyStatusCandidate,
      'rejected' => l10n.portMyStatusRejected,
      'invited' => l10n.portMyStatusInvited,
      _ => null,
    };
    final offerOpen = status == 'candidate' && port.isPaid && port.membership != null;
    return PortColumns(
      onRefresh: onChanged,
      main: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            StatusBadge(label: portStatusLabel(l10n, port.status), tone: portStatusTone(port.status)),
            if (port.paymentVerified) StatusBadge(label: l10n.commonPaymentVerified, tone: BadgeTone.success, icon: AppIcons.checkCircle),
          ],
        ),
        PortCard(
          title: l10n.portAbout,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(port.desc.isEmpty ? l10n.commonNoDescriptionYet : port.desc, style: AppText.body.copyWith(color: c.textBody, height: 1.5)),
              const SizedBox(height: 10),
              FactRow(label: l10n.portPrice, value: port.isPaid ? moneyText(port.budget, port.currency) : l10n.commonNotSet),
              FactRow(label: l10n.commonDueDate2, value: port.deadlineDate == null ? '—' : context.formatDate(port.deadlineDate)),
              FactRow(label: l10n.commonTeam, value: l10n.commonPeopleCount(port.team.length)),
              FactRow(label: l10n.portTabHiring, value: port.isHiring ? l10n.portHiringOpen : l10n.portHiringPaused),
            ],
          ),
        ),
        if (tasks.isNotEmpty) _PublicTasksCard(tasks: tasks),
      ],
      side: [
        PortCard(
          title: l10n.portOpenRoles,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (port.roles.isNotEmpty) PortTags(port.roles) else Text(l10n.portAnyRole, style: AppText.body.copyWith(color: c.textMuted)),
              for (final (kind, tags) in [(PortTagKind.professions, port.professions), (PortTagKind.skills, port.skills)])
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    kind.label(l10n),
                    style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  PortTags(tags.map((tag) => tag.name)),
                ],
              const SizedBox(height: 14),
              if (statusText != null) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusBadge(label: statusText, tone: status == 'rejected' ? BadgeTone.danger : BadgeTone.info),
                ),
                const SizedBox(height: 12),
              ],
              if (status == 'invited')
                Row(
                  children: [
                    Expanded(
                      child: AppButton.primary(label: l10n.commonAccept, onPressed: () => _answer(context, true)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(label: l10n.commonDecline, onPressed: () => _answer(context, false)),
                    ),
                  ],
                ),
              if (offerOpen)
                AppButton.primary(
                  label: l10n.portViewOffer,
                  icon: AppIcons.contract,
                  onPressed: () async {
                    await showOfferModal(context, api: api, memberId: port.membership!, closed: port.isClosed);
                    await onChanged();
                  },
                ),
              if (status == null && !port.isClosed)
                AppButton.primary(
                  label: port.isHiring ? l10n.commonRequestToJoin : l10n.portHiringPausedButton,
                  icon: AppIcons.userPlus,
                  onPressed: port.isHiring ? () => _join(context) : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PublicTasksCard extends StatefulWidget {
  const _PublicTasksCard({required this.tasks});

  final List<PublicTask> tasks;

  @override
  State<_PublicTasksCard> createState() => _PublicTasksCardState();
}

class _PublicTasksCardState extends State<_PublicTasksCard> {
  String? _shown;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final done = widget.tasks.where((t) => t.group == TaskGroup.done).length;
    return PortCard(
      title: l10n.navTasks,
      subtitle: l10n.taskBoardSummary('$done', '${widget.tasks.length - done}'),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, task) in widget.tasks.indexed) ...[if (i > 0) Divider(height: 1, color: c.borderSoft), _row(context, task)],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, PublicTask task) {
    final c = context.colors;
    final l10n = context.l10n;
    final open = _shown == task.key;
    final hasDesc = task.desc.trim().isNotEmpty;
    final isDone = task.group == TaskGroup.done;
    return Pressable(
      onTap: hasDesc ? () => setState(() => _shown = open ? null : task.key) : null,
      semanticLabel: '${task.key} ${task.title}',
      selected: hasDesc ? open : null,
      builder: (context, state) => Container(
        color: state.active ? c.surface2 : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                children: [
                  TypeMark(type: task.type, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      task.title,
                      maxLines: open ? null : 2,
                      overflow: open ? null : TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDone ? c.textMuted : c.textStrong,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (hasDesc) ...[
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: AppDurations.fast,
                      child: AppIcon(AppIcons.chevronDown, size: 16, color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const SizedBox(width: 26),
                Text(
                  task.key,
                  style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.textMuted),
                ),
                const SizedBox(width: 8),
                PriorityMark(priority: task.priority, size: 14),
                const SizedBox(width: 6),
                LevelMark(level: task.level, size: 14),
                const Spacer(),
                StatusBadge(label: l10n.groupLabel(task.group), tone: context.groupTone(task.group)),
              ],
            ),
            if (open) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 26),
                child: SelectableText(task.desc, style: AppText.body.copyWith(color: c.textBody, height: 1.5)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
