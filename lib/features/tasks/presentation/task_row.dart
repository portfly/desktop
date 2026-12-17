import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/board.dart';
import '../../../l10n/l10n.dart';
import '../data/task_models.dart';
import 'task_labels.dart';
import 'task_marks.dart';

const _cellStatus = 140.0;
const _cellPriority = 110.0;
const _cellAssignees = 120.0;
const _cellAction = 56.0;
const _cellStatusCompact = 48.0;
const _cellActionCompact = 48.0;
const taskTableWidth = 1200.0;

List<BoardColumn> taskBoardColumns(AppLocalizations l10n, {bool showAction = true}) => [
  BoardColumn(l10n.commonStatus, _cellStatus),
  BoardColumn(l10n.commonPriority, _cellPriority),
  BoardColumn(l10n.taskFieldAssignees, _cellAssignees),
  if (showAction) const BoardColumn('', _cellAction),
];

Color taskGroupColor(TaskGroup group) => switch (group) {
  TaskGroup.todo => AppColors.statusGray,
  TaskGroup.progress => AppColors.statusBlue,
  TaskGroup.review => AppColors.statusAmber,
  TaskGroup.done => AppColors.statusGreen,
};

Color _priorityColor(TaskPriority priority) => switch (priority) {
  TaskPriority.high => AppColors.statusRed,
  TaskPriority.medium => AppColors.statusTeal,
  TaskPriority.low => AppColors.statusGray,
};

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.onTap,
    this.portName,
    this.action,
    this.showStatus = true,
    this.onStatus,
    this.table,
    this.showAction = true,
    this.selected = false,
    this.handle,
  });

  final TaskItem task;
  final VoidCallback onTap;
  final String? portName;
  final Widget? action;
  final bool showStatus;
  final VoidCallback? onStatus;
  final bool? table;
  final bool showAction;
  final bool selected;
  final Widget? handle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = taskGroupColor(task.group);
    final wide = table ?? context.boardWide;
    final status = StatusCell(
      label: l10n.groupLabel(task.group),
      color: color,
      tooltip: l10n.taskMoveTo,
      onTap: onStatus,
      soft: true,
      iconOnly: !wide,
      leading: AppIcon(groupIcon(task.group), size: 14, strokeWidth: 2, color: color),
    );
    final title = Text(
      task.title,
      maxLines: wide ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: AppText.body.copyWith(
        fontWeight: FontWeight.w600,
        color: task.done ? c.textFaint : c.textStrong,
        decoration: task.done ? TextDecoration.lineThrough : null,
      ),
    );
    final key = Text(
      task.key,
      style: AppText.small.copyWith(color: c.textFaint, fontWeight: FontWeight.w500, letterSpacing: 0.3),
    );
    final port = portName ?? '';
    final place = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        key,
        if (port.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('·', style: AppText.small.copyWith(color: c.textFaint)),
          ),
          Flexible(
            child: Text(
              port,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.small.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ],
    );
    final actionCell = Center(child: action ?? const SizedBox.shrink());
    if (wide) {
      return BoardRow(
        color: color,
        highlight: task.running,
        selected: selected,
        semanticLabel: '${task.key} ${task.title}',
        onTap: onTap,
        title: Row(
          children: [
            ?handle,
            TypeMark(type: task.type, size: 16),
            if (port.isEmpty) ...[
              const SizedBox(width: 6),
              key,
              const SizedBox(width: 14),
              Expanded(child: title),
            ] else ...[
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 2), place],
                ),
              ),
            ],
            const SizedBox(width: 8),
            LevelMark(level: task.level, size: 16),
            const SizedBox(width: 8),
            TimeSpent(task: task),
          ],
        ),
        cells: [
          if (showStatus) (_cellStatus, status),
          (
            _cellPriority,
            StatusCell(
              label: l10n.priorityLabel(task.priority),
              color: _priorityColor(task.priority),
              soft: true,
              leading: PriorityMark(priority: task.priority, size: 14),
            ),
          ),
          (_cellAssignees, Center(child: AssigneeStack(people: task.assignees, size: 28))),
          if (showAction) (_cellAction, actionCell),
        ],
      );
    }
    return BoardRow(
      color: color,
      highlight: task.running,
      selected: selected,
      minHeight: 64,
      semanticLabel: '${task.key} ${task.title}',
      onTap: onTap,
      title: Row(
        children: [
          ?handle,
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                const SizedBox(height: 4),
                Row(
                  children: [
                    TypeMark(type: task.type, size: 14),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(child: place),
                          const SizedBox(width: 7),
                          LevelMark(level: task.level, size: 14),
                          const SizedBox(width: 5),
                          PriorityMark(priority: task.priority, size: 14),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    TimeSpent(task: task),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      cells: [if (showStatus) (_cellStatusCompact, status), if (action != null) (_cellActionCompact, actionCell)],
    );
  }
}

class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.all(AppRadius.xl),
        border: Border.all(color: c.borderSoft),
      ),
      child: Column(children: children),
    );
  }
}
