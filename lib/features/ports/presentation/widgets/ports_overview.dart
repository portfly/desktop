import 'package:flutter/material.dart';

import '../../../../core/format/dates.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/side_pane.dart';
import '../../../../l10n/l10n.dart';
import '../../../tasks/application/task_dates.dart';
import '../../../tasks/data/task_models.dart';
import '../../../tasks/presentation/task_labels.dart';
import '../../../tasks/presentation/task_marks.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import 'port_labels.dart';
import 'port_layout.dart';

const _shownTasks = 6;
const _shownDue = 4;

bool _isLate(Port port) {
  final due = port.deadlineDate;
  return due != null && !port.isClosed && dayOf(due.toLocal()).isBefore(dayOf(DateTime.now()));
}

/// Portlar xulosasi: faol va ko'rib chiqilayotgan portlar, menga biriktirilgan vazifalar, muddati yaqinlar.
class PortsOverview extends StatelessWidget {
  const PortsOverview({super.key, required this.ports, required this.myTasks, required this.onSelect, required this.onOpenTask});

  final List<Port> ports;
  final List<TaskItem>? myTasks;
  final ValueChanged<Port> onSelect;
  final ValueChanged<TaskItem> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final active = ports.where((p) => p.status == 'track' || p.status == 'risk').length;
    final review = ports.where((p) => p.status == 'review').length;
    final mine = myTasks;
    final due = [
      for (final p in ports)
        if (!p.isClosed && p.deadlineDate != null) p,
    ]..sort((a, b) => a.deadlineDate!.compareTo(b.deadlineDate!));
    return SidePane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaneHeader(title: PaneTitle(l10n.commonOverview)),
          PaneSection(
            children: [
              PaneStatGrid(
                columns: 3,
                stats: [
                  PaneStat(value: '$active', label: l10n.taskTabActive),
                  PaneStat(value: '$review', label: l10n.commonInReview),
                  PaneStat(value: mine == null ? '–' : '${mine.length}', label: l10n.taskScreenTitle),
                ],
              ),
            ],
          ),
          PaneSection(
            label: l10n.portsAssignedToMe,
            children: [
              if (mine == null)
                const SizedBox(
                  height: 44,
                  child: Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))),
                )
              else if (mine.isEmpty)
                PaneHint(l10n.portsNoMyTasks)
              else
                for (final task in mine.take(_shownTasks)) _TaskLine(task: task, onTap: () => onOpenTask(task)),
            ],
          ),
          if (due.isNotEmpty)
            PaneSection(
              label: l10n.portsDueSoon,
              children: [
                for (final port in due.take(_shownDue))
                  PaneLine(
                    leading: PortLogo(name: port.name, id: port.id, size: 28),
                    title: port.name,
                    trailing: Text(
                      context.formatDate(port.deadlineDate),
                      style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: _isLate(port) ? c.dangerText : c.textSecondary),
                    ),
                    onTap: () => onSelect(port),
                  ),
              ],
            ),
          PaneTip(l10n.portsSelectHint),
        ],
      ),
    );
  }
}

class _TaskLine extends StatelessWidget {
  const _TaskLine({required this.task, required this.onTap});

  final TaskItem task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PaneLine(
      leading: TypeMark(type: task.type, size: 16),
      title: task.title,
      subtitle: '${task.key} · ${context.l10n.groupLabel(task.group)}',
      onTap: onTap,
    );
  }
}

/// Tanlangan port xulosasi: holat, progress, egasi, muddat va narx; portni ochish tugmasi bilan.
class PortSummary extends StatelessWidget {
  const PortSummary({super.key, required this.port, required this.onClose, required this.onOpen});

  final Port port;
  final VoidCallback onClose;
  final VoidCallback onOpen;

  static const _split = [TaskGroup.todo, TaskGroup.progress, TaskGroup.review, TaskGroup.done];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final stats = port.stats;
    final owner = port.owner;
    final counts = {TaskGroup.todo: stats.todo, TaskGroup.progress: stats.progress, TaskGroup.review: stats.review, TaskGroup.done: stats.done};
    return SidePane(
      header: PaneHeader(
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusBadge(label: portStatusLabel(l10n, port.status), tone: portStatusTone(port.status)),
        ),
        actions: [AppIconButton(icon: AppIcons.x, label: l10n.close, onPressed: onClose)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaneSection(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PortLogo(name: port.name, id: port.id, size: 48),
              ),
              const SizedBox(height: 12),
              Text(port.name, style: AppText.title.copyWith(color: c.textStrong)),
              if (port.desc.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  port.desc,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: c.textSecondary),
                ),
              ],
              const SizedBox(height: 14),
              AppButton.primary(label: l10n.commonOpenPort, icon: AppIcons.arrowRight, block: true, onPressed: onOpen),
            ],
          ),
          PaneSection(
            label: l10n.commonProgress,
            trailing: Text(
              '${stats.percent}%',
              style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: c.textSecondary),
            ),
            children: [
              PaneBar(value: stats.percent / 100, color: c.accent, height: 8),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  for (final g in _split)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: g == TaskGroup.todo ? c.textFaint : context.groupColor(g)),
                        ),
                        const SizedBox(width: 6),
                        Text('${counts[g]} ${l10n.groupLabel(g)}', style: AppText.small.copyWith(color: c.textSecondary)),
                      ],
                    ),
                ],
              ),
            ],
          ),
          PaneSection(
            children: [
              if (owner != null)
                PaneFact(
                  label: l10n.commonOwner,
                  value: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      UserAvatar(name: owner.name, photo: owner.photo, size: 20),
                      const SizedBox(width: 6),
                      Flexible(child: Text(owner.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
              PaneFact(
                label: l10n.commonDueDate2,
                value: Text(
                  port.deadlineDate == null ? '–' : context.formatDate(port.deadlineDate),
                  style: _isLate(port) ? TextStyle(color: c.dangerText) : null,
                ),
              ),
              PaneFact(
                label: l10n.portPrice,
                value: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(port.isPaid ? moneyText(port.budget, port.currency) : l10n.commonNotSet),
                    if (port.paymentVerified) ...[const SizedBox(width: 6), StatusBadge(label: l10n.commonPaymentVerified, tone: BadgeTone.success)],
                  ],
                ),
              ),
              if (port.isOwner && port.isPaid)
                PaneFact(label: l10n.portPaid, value: Text(port.paidAmount == null ? '–' : moneyText(port.paidAmount, port.currency)))
              else
                PaneFact(label: l10n.portYourRole, value: Text(port.isOwner ? l10n.commonOwner : l10n.commonMember)),
            ],
          ),
        ],
      ),
    );
  }
}
