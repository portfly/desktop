import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../data/task_models.dart';
import 'pick_sheet.dart';
import 'task_labels.dart';
import 'task_marks.dart';

Future<TaskGroup?> pickTaskGroup(BuildContext context, TaskGroup current, {bool manage = true}) {
  final l10n = context.l10n;
  return pickOne<TaskGroup>(
    context,
    title: l10n.taskMoveTo,
    options: [
      for (final g in TaskGroup.targets(manage: manage))
        if (g != current)
          PickOption(
            value: g,
            label: l10n.groupLabel(g),
            leading: AppIcon(groupIcon(g), size: 18, strokeWidth: 1.8, color: context.groupColor(g)),
          ),
    ],
  );
}

class BoardCard extends StatelessWidget {
  const BoardCard({super.key, required this.task, required this.onOpen, this.onMove, this.manage = true});

  final TaskItem task;
  final VoidCallback onOpen;
  final ValueChanged<TaskGroup>? onMove;
  final bool manage;

  Future<void> _pickGroup(BuildContext context) async {
    final group = await pickTaskGroup(context, task.group, manage: manage);
    if (group != null) onMove?.call(group);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Pressable(
      onTap: onOpen,
      semanticLabel: '${task.key} ${task.title}',
      builder: (context, s) => Container(
        padding: const EdgeInsetsDirectional.only(start: 12, top: 4, bottom: 12, end: 2),
        decoration: BoxDecoration(
          color: s.active ? c.surface2 : c.surface,
          borderRadius: AppRadius.all(AppRadius.lg),
          border: Border.all(color: c.borderSoft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(top: 8, end: onMove == null ? 10 : 0),
                    child: Text(
                      task.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyLg.copyWith(
                        fontWeight: FontWeight.w600,
                        color: task.done ? c.textFaint : c.text,
                        decoration: task.done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ),
                if (onMove != null) AppIconButton(icon: AppIcons.columns, label: l10n.taskMoveTo, color: c.textMuted, onPressed: () => _pickGroup(context)),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TypeMark(type: task.type, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        task.key,
                        style: AppText.small.copyWith(color: c.textMuted, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  PriorityMark(priority: task.priority, size: 16),
                  LevelMark(level: task.level, size: 16),
                  TimeSpent(task: task),
                  AssigneeStack(people: task.assignees, size: 22),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
