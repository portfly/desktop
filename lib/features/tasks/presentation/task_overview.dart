import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/side_pane.dart';
import '../../../l10n/l10n.dart';
import '../application/task_filters.dart';
import '../data/task_models.dart';
import 'task_labels.dart';
import 'task_marks.dart';

const _statusOrder = [TaskGroup.todo, TaskGroup.progress, TaskGroup.review, TaskGroup.done];

/// Vazifalar xulosasi: progress, holat va muhimlik bo'yicha, jamoada port va odamlar bo'yicha.
class TaskOverview extends StatelessWidget {
  const TaskOverview({super.key, required this.tasks, this.team = false, this.portName, this.onPick, this.tip, this.extra});

  final List<TaskItem> tasks;
  final bool team;
  final String Function(int portId)? portName;
  final ValueChanged<TaskGroup>? onPick;
  final String? tip;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final counts = {for (final g in TaskGroup.values) g: 0};
    final open = <TaskPriority, int>{for (final p in TaskPriority.values) p: 0};
    for (final t in tasks) {
      counts[t.group] = counts[t.group]! + 1;
      if (!t.done) open[t.priority] = open[t.priority]! + 1;
    }
    final openTotal = tasks.length - counts[TaskGroup.done]!;
    final percent = progressPercent(tasks);
    final ports = team && portName != null ? _byPort() : const <(int, int)>[];
    final people = team ? _byPerson(l10n.taskUnassigned) : const <_PersonStat>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaneHeader(title: PaneTitle(l10n.commonOverview)),
        PaneSection(
          label: l10n.commonProgress,
          trailing: Text(
            '$percent%',
            style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: c.textSecondary),
          ),
          children: [
            PaneBar(value: percent / 100, color: c.accent, height: 8),
            const SizedBox(height: 10),
            PaneHint('${l10n.taskProgressHint('${counts[TaskGroup.done]}', tasks.length)} · ${l10n.portStatProgressHint}'),
          ],
        ),
        PaneSection(
          label: l10n.taskByStatus,
          children: [
            PaneStatGrid(
              stats: [
                for (final g in _statusOrder)
                  PaneStat(
                    value: '${counts[g]}',
                    label: l10n.groupLabel(g),
                    icon: groupIcon(g),
                    color: g == TaskGroup.todo ? c.textMuted : context.groupColor(g),
                    onTap: onPick == null ? null : () => onPick!(g),
                  ),
              ],
            ),
          ],
        ),
        PaneSection(
          label: l10n.taskByPriority,
          children: [
            for (final p in TaskPriority.values)
              PaneBarRow(
                name: Row(
                  children: [
                    PriorityMark(priority: p, size: 15),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.priorityLabel(p),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
                value: openTotal == 0 ? 0 : open[p]! / openTotal,
                color: priorityColor(context, p),
                trailing: '${open[p]}',
              ),
          ],
        ),
        if (ports.length > 1)
          PaneSection(
            label: l10n.taskByPort,
            children: [
              for (final (id, percent) in ports)
                PaneBarRow(
                  name: Text(
                    portName!(id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                  ),
                  nameWidth: 120,
                  value: percent / 100,
                  color: c.accent,
                  trailing: '$percent%',
                  trailingWidth: 40,
                ),
            ],
          ),
        if (people.isNotEmpty)
          PaneSection(
            label: l10n.taskByPerson,
            gap: 12,
            children: [
              for (final (i, person) in people.indexed) ...[if (i > 0) const SizedBox(height: 12), _PersonRow(stat: person)],
            ],
          ),
        ?extra,
        if (tip != null) PaneTip(tip!),
      ],
    );
  }

  List<(int, int)> _byPort() {
    final groups = <int, (int, int)>{};
    for (final t in tasks) {
      final (total, done) = groups[t.portId] ?? (0, 0);
      groups[t.portId] = (total + 1, done + (t.done ? 1 : 0));
    }
    return [for (final MapEntry(key: id, value: (total, done)) in groups.entries) (id, (done * 100 / total).round())]..sort((a, b) => a.$2.compareTo(b.$2));
  }

  List<_PersonStat> _byPerson(String unassigned) {
    final people = <int, _PersonStat>{};
    for (final t in tasks) {
      for (final person in t.assignees.isEmpty ? const <Person?>[null] : t.assignees) {
        final row = people.putIfAbsent(person?.id ?? 0, () => _PersonStat(person, person?.name ?? unassigned));
        row.total++;
        if (t.done) row.done++;
      }
    }
    return people.values.toList()..sort((a, b) {
      final none = (a.person == null ? 1 : 0) - (b.person == null ? 1 : 0);
      return none != 0 ? none : b.open - a.open;
    });
  }
}

class _PersonStat {
  _PersonStat(this.person, this.name);

  final Person? person;
  final String name;
  int total = 0;
  int done = 0;

  int get open => total - done;

  int get percent => total == 0 ? 0 : (done * 100 / total).round();
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.stat});

  final _PersonStat stat;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final person = stat.person;
    return Row(
      children: [
        if (person == null)
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.border, width: 1.5),
            ),
            child: AppIcon(AppIcons.user, size: 12, color: c.textFaint),
          )
        else
          UserAvatar(name: stat.name, photo: person.photo, size: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      stat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(context.l10n.taskPersonStat('${stat.open}', '${stat.percent}'), style: AppText.small.copyWith(color: c.textSecondary)),
                ],
              ),
              const SizedBox(height: 5),
              PaneBar(value: stat.percent / 100, color: c.accent, height: 5),
            ],
          ),
        ),
      ],
    );
  }
}
