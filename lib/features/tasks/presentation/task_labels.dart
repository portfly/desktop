import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/display.dart';
import '../../../l10n/l10n.dart';
import '../data/task_models.dart';

extension TaskLabels on AppLocalizations {
  String groupLabel(TaskGroup group) => switch (group) {
    TaskGroup.todo => commonToDo,
    TaskGroup.progress => commonInProgress,
    TaskGroup.review => commonInReview,
    TaskGroup.done => commonDone,
  };

  String priorityLabel(TaskPriority priority) => switch (priority) {
    TaskPriority.high => commonHigh,
    TaskPriority.medium => commonMedium,
    TaskPriority.low => commonLow,
  };

  String levelLabel(TaskLevel level) => switch (level) {
    TaskLevel.easy => taskLevelEasy,
    TaskLevel.normal => taskLevelNormal,
    TaskLevel.hard => taskLevelHard,
  };

  String typeLabel(TaskType type) => switch (type) {
    TaskType.story => taskTypeStory,
    TaskType.task => commonTask,
    TaskType.bug => taskTypeBug,
  };
}

extension TaskContext on BuildContext {
  BadgeTone groupTone(TaskGroup group) => switch (group) {
    TaskGroup.todo => BadgeTone.neutral,
    TaskGroup.progress => BadgeTone.info,
    TaskGroup.review => BadgeTone.warning,
    TaskGroup.done => BadgeTone.success,
  };

  Color groupColor(TaskGroup group) {
    final c = colors;
    return switch (group) {
      TaskGroup.todo => c.textFaint,
      TaskGroup.progress => c.accent,
      TaskGroup.review => c.warning,
      TaskGroup.done => c.success,
    };
  }
}
