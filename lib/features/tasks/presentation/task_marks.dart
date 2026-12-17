import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../application/task_time.dart';
import '../data/task_models.dart';
import 'task_labels.dart';

Color priorityColor(BuildContext context, TaskPriority priority) {
  final c = context.colors;
  return switch (priority) {
    TaskPriority.high => c.danger,
    TaskPriority.medium => c.success,
    TaskPriority.low => c.warning,
  };
}

Color levelColor(BuildContext context, TaskLevel level) {
  final c = context.colors;
  return switch (level) {
    TaskLevel.easy => c.success,
    TaskLevel.normal => c.accent,
    TaskLevel.hard => c.danger,
  };
}

Color typeColor(BuildContext context, TaskType type) {
  final c = context.colors;
  return switch (type) {
    TaskType.story => c.success,
    TaskType.task => c.accent,
    TaskType.bug => c.danger,
  };
}

AppIcons typeIcon(TaskType type) => switch (type) {
  TaskType.story => AppIcons.typeStory,
  TaskType.task => AppIcons.typeTask,
  TaskType.bug => AppIcons.typeBug,
};

AppIcons groupIcon(TaskGroup group) => switch (group) {
  TaskGroup.todo => AppIcons.circle,
  TaskGroup.progress => AppIcons.circleDot,
  TaskGroup.review => AppIcons.eye,
  TaskGroup.done => AppIcons.checkCircle,
};

class PriorityMark extends StatelessWidget {
  const PriorityMark({super.key, required this.priority, this.size = 18, this.label = false, this.color});

  final TaskPriority priority;
  final double size;
  final bool label;
  final Color? color;

  static const _shapes = {
    TaskPriority.high: [
      ([Offset(3, 5.5), Offset(8, 2.5), Offset(13, 5.5)], 1.0),
      ([Offset(3, 9.5), Offset(8, 6.5), Offset(13, 9.5)], 0.72),
      ([Offset(3, 13.5), Offset(8, 10.5), Offset(13, 13.5)], 0.45),
    ],
    TaskPriority.medium: [
      ([Offset(3, 4), Offset(13, 4)], 1.0),
      ([Offset(3, 8), Offset(13, 8)], 1.0),
      ([Offset(3, 12), Offset(13, 12)], 1.0),
    ],
    TaskPriority.low: [
      ([Offset(3, 2.5), Offset(8, 5.5), Offset(13, 2.5)], 0.45),
      ([Offset(3, 6.5), Offset(8, 9.5), Offset(13, 6.5)], 0.72),
      ([Offset(3, 10.5), Offset(8, 13.5), Offset(13, 10.5)], 1.0),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = color ?? priorityColor(context, priority);
    final text = l10n.priorityLabel(priority);
    final mark = CustomPaint(size: Size.square(size), painter: _PolylinePainter(_shapes[priority]!, tone));
    return Semantics(
      label: l10n.taskPriorityOf(text),
      child: label
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                mark,
                const SizedBox(width: 6),
                Text(text, style: AppText.caption.copyWith(color: context.colors.textSecondary)),
              ],
            )
          : Tooltip(message: l10n.taskPriorityOf(text), child: mark),
    );
  }
}

class _PolylinePainter extends CustomPainter {
  _PolylinePainter(this.lines, this.color);

  final List<(List<Offset>, double)> lines;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 16;
    for (final (points, fade) in lines) {
      final paint = Paint()
        ..color = color.withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final path = Path()..moveTo(points.first.dx * scale, points.first.dy * scale);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx * scale, p.dy * scale);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_PolylinePainter old) => old.color != color || old.lines != lines;
}

class LevelMark extends StatelessWidget {
  const LevelMark({super.key, required this.level, this.size = 18, this.label = false});

  final TaskLevel level;
  final double size;
  final bool label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = levelColor(context, level);
    final text = l10n.levelLabel(level);
    final off = Color.lerp(context.colors.border, color, 0.22)!;
    final mark = CustomPaint(size: Size.square(size), painter: _LevelPainter(level.weight, color, off));
    return Semantics(
      label: l10n.taskLevelOf(text),
      child: label
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                mark,
                const SizedBox(width: 6),
                Text(text, style: AppText.caption.copyWith(color: context.colors.textSecondary)),
              ],
            )
          : Tooltip(message: l10n.taskLevelOf(text), child: mark),
    );
  }
}

class _LevelPainter extends CustomPainter {
  _LevelPainter(this.weight, this.on, this.off);

  final int weight;
  final Color on;
  final Color off;

  static const _bars = [Rect.fromLTWH(2, 9, 3, 5), Rect.fromLTWH(6.5, 5.5, 3, 8.5), Rect.fromLTWH(11, 2, 3, 12)];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 16;
    for (var i = 0; i < _bars.length; i++) {
      final r = _bars[i];
      final rect = Rect.fromLTWH(r.left * scale, r.top * scale, r.width * scale, r.height * scale);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(scale)), Paint()..color = i < weight ? on : off);
    }
  }

  @override
  bool shouldRepaint(_LevelPainter old) => old.weight != weight || old.on != on || old.off != off;
}

class TypeMark extends StatelessWidget {
  const TypeMark({super.key, required this.type, this.size = 18});

  final TaskType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.typeLabel(type);
    return Tooltip(
      message: text,
      child: Semantics(
        label: text,
        child: AppIcon(typeIcon(type), size: size, strokeWidth: 1.8, color: typeColor(context, type)),
      ),
    );
  }
}

class AssigneeStack extends StatelessWidget {
  const AssigneeStack({super.key, required this.people, this.size = 24, this.max = 3});

  final List<Person> people;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    if (people.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final shown = people.take(max).toList();
    final extra = people.length - shown.length;
    final step = size * 0.7;
    final width = step * (shown.length - 1) + size + (extra > 0 ? size * 0.9 : 0);
    return Semantics(
      label: people.map((p) => p.name).join(', '),
      child: SizedBox(
        width: width,
        height: size,
        child: Stack(
          children: [
            for (var i = 0; i < shown.length; i++)
              PositionedDirectional(
                start: step * i,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.surface, width: 1.5),
                  ),
                  child: UserAvatar(name: shown[i].name, photo: shown[i].photo, size: size),
                ),
              ),
            if (extra > 0)
              PositionedDirectional(
                start: step * shown.length,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Text(
                    '+$extra',
                    style: AppText.small.copyWith(color: c.textMuted, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LiveClock extends StatefulWidget {
  const LiveClock({super.key, required this.builder, this.active = true});

  final Widget Function(BuildContext context, DateTime now) builder;
  final bool active;

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  DateTime _now = DateTime.now();
  Stream<int>? _stream;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(LiveClock old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  void _sync() {
    _stream = widget.active ? Stream.periodic(const Duration(seconds: 1), (i) => i) : null;
  }

  @override
  Widget build(BuildContext context) {
    final stream = _stream;
    if (stream == null) return widget.builder(context, _now);
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, _) {
        _now = DateTime.now();
        return widget.builder(context, _now);
      },
    );
  }
}

class TimeSpent extends StatelessWidget {
  const TimeSpent({super.key, required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    if (!task.running && task.timeSpent == 0) return const SizedBox.shrink();
    return LiveClock(
      active: task.running,
      builder: (context, now) {
        if (task.running) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: c.accentTint, borderRadius: AppRadius.all(12)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                Text(
                  stopwatchLabel(task.liveSession(now)),
                  style: AppText.small.copyWith(color: c.accentSoft, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(AppIcons.clock, size: 12, color: c.textMuted),
            const SizedBox(width: 4),
            Text(spentLabel(l10n, task.timeSpent), style: AppText.small.copyWith(color: c.textMuted)),
          ],
        );
      },
    );
  }
}

class SortByPriorityButton extends StatelessWidget {
  const SortByPriorityButton({super.key, required this.onPressed, this.label = false});

  final VoidCallback onPressed;
  final bool label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.l10n.taskSortByPriority;
    return Pressable(
      onTap: onPressed,
      tooltip: label ? null : text,
      semanticLabel: text,
      builder: (context, state) => Container(
        height: 44,
        constraints: const BoxConstraints(minWidth: 44),
        padding: EdgeInsets.symmetric(horizontal: label ? 12 : 0),
        decoration: BoxDecoration(color: state.active ? c.surface2 : Colors.transparent, borderRadius: AppRadius.all(AppRadius.md)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PriorityMark(priority: TaskPriority.high, size: 16),
            if (label) ...[
              const SizedBox(width: 6),
              Text(
                text,
                style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TaskPlayButton extends StatelessWidget {
  const TaskPlayButton({super.key, required this.label, required this.onPressed, this.running = false, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final bool running;
  final AppIcons? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: label,
        tooltip: label,
        builder: (context, s) => SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedContainer(
              duration: AppDurations.fast,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: running ? c.accentTint : (s.active ? c.surface2 : c.surface),
                borderRadius: AppRadius.all(9),
                border: Border.all(color: running ? c.accent.withValues(alpha: 0.45) : c.border),
              ),
              child: AppIcon(icon ?? (running ? AppIcons.pause : AppIcons.play), size: 14, strokeWidth: 2, color: running ? c.link : c.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
