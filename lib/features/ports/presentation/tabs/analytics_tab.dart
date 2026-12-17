import 'package:flutter/material.dart';

import '../../../../core/widgets/state_views.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';
import '../widgets/port_layout.dart';

class AnalyticsTab extends StatefulWidget {
  const AnalyticsTab({super.key, required this.port, required this.api});

  final Port port;
  final PortsApi api;

  @override
  State<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends State<AnalyticsTab> {
  List<PortTaskBrief> _tasks = const [];
  List<PortMember> _members = const [];
  Object? _error;
  bool _loading = true;

  Port get _port => widget.port;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([widget.api.tasks(_port.id), widget.api.members(_port.id)]);
      if (!mounted) return;
      setState(() {
        _tasks = results[0] as List<PortTaskBrief>;
        _members = results[1] as List<PortMember>;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  double _share(int count, int total) => total == 0 ? 0 : count / total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    if (_loading) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent));
    if (_error != null) {
      return Center(
        child: ErrorState(error: _error, onRetry: _load),
      );
    }
    final stats = _port.stats;
    final open = _tasks.where((t) => !t.isDone).toList();
    final bugs = open.where((t) => t.type == 'bug').length;
    final total = _tasks.length;
    final statusRows = [
      (l10n.commonToDo, stats.todo),
      (l10n.commonInProgress, stats.progress),
      (l10n.portStatusReviewTask, stats.review),
      (l10n.commonDone, stats.done),
    ];
    final statusTotal = statusRows.fold<int>(0, (sum, r) => sum + r.$2);
    final typeRows = [(l10n.portTypeStories, 'story'), (l10n.navTasks, 'task'), (l10n.portTypeBugs, 'bug')];
    final load = [
      for (final t in _port.team)
        (
          t.user.name,
          open.where((x) => x.assigneeIds.contains(t.user.id)).length,
          open.where((x) => x.assigneeIds.contains(t.user.id)).fold<int>(0, (sum, x) => sum + x.weight),
        ),
    ]..sort((a, b) => b.$3.compareTo(a.$3));
    final maxLoad = load.fold<int>(1, (m, r) => r.$3 > m ? r.$3 : m);
    final funnel = [
      (l10n.portStageRequested, 'request'),
      (l10n.portStageCandidates, 'candidate'),
      (l10n.portStageAccepted, 'accepted'),
      (l10n.portStageRejected, 'rejected'),
    ];
    final applicants = _members.where((m) => m.status != 'invited').toList();
    return PortScroll(
      onRefresh: _load,
      children: [
        StatGrid(
          tiles: [
            StatTile(label: l10n.portAnalyticsCompleted, value: '${stats.percent}%', hint: l10n.portStatProgressHint),
            StatTile(label: l10n.portStatOpen, value: '${open.length}', hint: l10n.portAnalyticsTotal(total)),
            StatTile(label: l10n.portAnalyticsBugs, value: '$bugs', hint: bugs == 0 ? l10n.portAnalyticsNoBugs : l10n.portAnalyticsFixBugs),
            StatTile(
              label: l10n.portPaid,
              value: _port.isPaid ? '${percentOf(_port.paidAmount, _port.budget)}%' : '—',
              hint: _port.isPaid
                  ? l10n.portPaidOf(moneyText(_port.paidAmount ?? '0', _port.currency), moneyText(_port.budget, _port.currency))
                  : l10n.portNoPriceSet,
            ),
          ],
        ),
        PortGrid(
          children: [
            PortCard(
              title: l10n.portAnalyticsByStatus,
              subtitle: l10n.portAnalyticsByStatusHint,
              child: Column(
                children: [for (final r in statusRows) BarRow(label: r.$1, fraction: _share(r.$2, statusTotal), value: '${r.$2}')],
              ),
            ),
            PortCard(
              title: l10n.portAnalyticsWorkload,
              subtitle: l10n.portAnalyticsWorkloadHint,
              child: Column(
                children: [
                  for (final r in load)
                    BarRow(label: r.$1, fraction: r.$3 / maxLoad, value: l10n.portAnalyticsOpenCount(r.$2), color: r.$3 > 8 ? c.danger : null),
                ],
              ),
            ),
            PortCard(
              title: l10n.portAnalyticsByType,
              subtitle: l10n.portAnalyticsByTypeHint,
              child: Column(
                children: [
                  for (final r in typeRows)
                    BarRow(
                      label: r.$1,
                      fraction: _share(_tasks.where((t) => t.type == r.$2).length, total),
                      value: '${_tasks.where((t) => t.type == r.$2).length}',
                    ),
                ],
              ),
            ),
            PortCard(
              title: l10n.portAnalyticsFunnel,
              subtitle: l10n.portAnalyticsFunnelHint,
              child: Column(
                children: [
                  for (final r in funnel)
                    BarRow(
                      label: r.$1,
                      fraction: _share(applicants.where((m) => m.status == r.$2).length, applicants.length),
                      value: '${applicants.where((m) => m.status == r.$2).length}',
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
