import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/side_pane.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/selection.dart';
import '../../../l10n/l10n.dart';
import '../application/task_time.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'task_editor.dart';
import 'task_images.dart';
import 'task_labels.dart';
import 'task_marks.dart';

Future<void> showTaskDetail(
  BuildContext context, {
  required TasksApi api,
  required TaskItem task,
  required PortRef? port,
  required int meId,
  required ValueChanged<TaskItem> onChanged,
  required VoidCallback onDeleted,
  VoidCallback? onTimerStarted,
}) {
  if (context.boardWide) {
    return showSidePanel<void>(
      context,
      store: AppServicesScope.of(context).storage,
      builder: (ctx) => TaskDetail(
        api: api,
        task: task,
        port: port,
        meId: meId,
        onChanged: onChanged,
        onDeleted: onDeleted,
        onTimerStarted: onTimerStarted,
        onClose: () => Navigator.pop(ctx),
      ),
    );
  }
  return showAppModal<void>(
    context,
    builder: (ctx) => TaskDetail(api: api, task: task, port: port, meId: meId, onChanged: onChanged, onDeleted: onDeleted, onTimerStarted: onTimerStarted),
  );
}

class TaskDetail extends StatefulWidget {
  const TaskDetail({
    super.key,
    required this.api,
    required this.task,
    required this.port,
    required this.meId,
    required this.onChanged,
    required this.onDeleted,
    this.onTimerStarted,
    this.onClose,
  });

  final TasksApi api;
  final TaskItem task;
  final PortRef? port;
  final int meId;
  final ValueChanged<TaskItem> onChanged;
  final VoidCallback onDeleted;
  final VoidCallback? onTimerStarted;
  final VoidCallback? onClose;

  @override
  State<TaskDetail> createState() => _TaskDetailState();
}

class _TaskDetailState extends State<TaskDetail> {
  late TaskItem _task = widget.task;
  List<TimerEntry> _entries = const [];
  DateTime _entriesAt = DateTime.now();
  bool _entriesLoaded = false;
  bool _busy = false;

  bool get _manage => widget.port?.manage ?? false;
  bool get _closed => widget.port?.closed ?? false;
  bool get _assigned => _task.isAssignedTo(widget.meId);
  bool get _canTrack => _manage || _assigned;
  bool get _canMove => !_closed && _task.movableBy(widget.meId, manage: _manage);

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void didUpdateWidget(TaskDetail old) {
    super.didUpdateWidget(old);
    if (identical(old.task, widget.task)) return;
    final other = old.task.id != widget.task.id;
    _task = widget.task;
    if (other) {
      _entries = const [];
      _entriesLoaded = false;
      _loadEntries();
    }
  }

  void _close() {
    final close = widget.onClose;
    if (close != null) {
      close();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _loadEntries() async {
    if (_task.backlog) {
      setState(() => _entriesLoaded = true);
      return;
    }
    try {
      final entries = await widget.api.taskTimers(_task.id);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _entriesAt = DateTime.now();
        _entriesLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _entriesLoaded = true);
    }
  }

  void _apply(TaskItem updated) {
    setState(() => _task = updated);
    widget.onChanged(updated);
  }

  Future<void> _toggleTimer() async {
    if (_busy) return;
    final starting = !_task.running;
    setState(() => _busy = true);
    TaskItem? updated;
    await runAction(context, () async {
      updated = starting ? await widget.api.startTimer(_task.id) : await widget.api.pauseTimer(_task.id);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (updated != null) {
      _apply(updated!);
      if (starting) widget.onTimerStarted?.call();
      _loadEntries();
    }
  }

  Future<void> _move(TaskGroup group) async {
    if (group == _task.group || _busy) return;
    setState(() => _busy = true);
    TaskItem? updated;
    await runAction(context, () async => updated = await widget.api.move(_task.id, group));
    if (!mounted) return;
    setState(() => _busy = false);
    if (updated != null) {
      _apply(updated!);
      _loadEntries();
    }
  }

  void _deleted() {
    if (!mounted) return;
    widget.onDeleted();
    _close();
  }

  Future<void> _edit() async {
    final port = widget.port;
    if (port == null) return;
    final updated = await showTaskEditor(context, api: widget.api, ports: [port], meId: widget.meId, task: _task, lockPort: true, onDeleted: _deleted);
    if (updated == null || !mounted) return;
    _apply(updated);
    _loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = _task;
    if (widget.onClose != null) return _panel(context);
    return AppModal(
      title: task.key,
      subtitle: widget.port?.name,
      footer: ModalActions(
        children: [
          if (_manage && !_closed) AppButton(label: l10n.edit, icon: AppIcons.edit, onPressed: _edit),
          AppButton.primary(label: l10n.close, onPressed: _close),
        ],
      ),
      child: _content(context),
    );
  }

  Widget _panel(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final task = _task;
    final port = widget.port?.name;
    return SidePane(
      header: PaneHeader(
        divider: false,
        title: Row(
          children: [
            TypeMark(type: task.type, size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                port == null || port.isEmpty ? task.key : '${task.key} · $port',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(color: c.textMuted, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          if (_manage && !_closed) AppIconButton(icon: AppIcons.edit, label: l10n.edit, onPressed: _edit),
          AppIconButton(icon: AppIcons.x, label: l10n.close, onPressed: _close),
        ],
      ),
      child: Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), child: _content(context)),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final task = _task;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(task.title, style: AppText.h3.copyWith(color: c.textStrong)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(label: l10n.groupLabel(task.group), tone: context.groupTone(task.group)),
            if (task.backlog) StatusBadge(label: l10n.commonBacklog, icon: AppIcons.list),
            TypeMark(type: task.type, size: 18),
            PriorityMark(priority: task.priority, label: true),
            LevelMark(level: task.level, label: true),
          ],
        ),
        if (_closed) ...[
          const SizedBox(height: 12),
          _Note(icon: AppIcons.lock, text: l10n.taskPortClosedNote),
        ] else if (!_canTrack && !_manage) ...[
          const SizedBox(height: 12),
          _Note(icon: AppIcons.lock, text: l10n.taskReadOnlyNote),
        ],
        if (task.desc.isNotEmpty) ...[const SizedBox(height: 14), Text(task.desc, style: AppText.body.copyWith(color: c.textBody, height: 1.55))],
        if (task.images.isNotEmpty) ...[const SizedBox(height: 14), TaskImages(images: task.images)],
        if (!task.backlog) ...[const SizedBox(height: 16), _timerPanel(context)],
        if (_canMove) ...[
          const SizedBox(height: 16),
          SectionLabel(l10n.commonStatus),
          const SizedBox(height: 8),
          ChipGroup<TaskGroup>(
            value: task.group,
            onChanged: _move,
            options: [for (final g in TaskGroup.targets(manage: _manage)) ChoiceOption(value: g, label: l10n.groupLabel(g), icon: groupIcon(g))],
          ),
        ],
        const SizedBox(height: 16),
        _row(
          context,
          l10n.taskFieldAssignees,
          task.assignees.isEmpty ? Text(l10n.taskUnassigned, style: AppText.body.copyWith(color: c.textMuted)) : _people(context, task.assignees),
        ),
        if (task.updatedAt != null) _row(context, l10n.taskUpdated, Text(context.timeAgo(task.updatedAt), style: AppText.body.copyWith(color: c.text))),
      ],
    );
  }

  Widget _people(BuildContext context, List<Person> people) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in people)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(name: p.name, photo: p.photo, size: 24),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(p.id == widget.meId ? context.l10n.commonYou : p.name, style: AppText.body.copyWith(color: c.text)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, Widget value) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(label, style: AppText.caption.copyWith(color: c.textMuted)),
          ),
          Expanded(
            child: Align(alignment: AlignmentDirectional.centerStart, child: value),
          ),
        ],
      ),
    );
  }

  Widget _timerPanel(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final task = _task;
    final blocked = switch (task.group) {
      TaskGroup.review => l10n.taskTimerReviewHint,
      TaskGroup.done => l10n.taskTimerDoneHint,
      _ => '',
    };
    final canPress = _canTrack && (task.running || (!_closed && task.trackable));

    return LiveClock(
      active: task.running || _entries.any((e) => e.isRunning),
      builder: (context, now) {
        final extra = now.difference(_entriesAt).inSeconds.clamp(0, 1 << 31);
        final byUser = <int, ({Person user, int seconds, bool running})>{};
        for (final e in _entries) {
          final row = byUser[e.user.id];
          final seconds = e.seconds + (e.isRunning ? extra : 0);
          byUser[e.user.id] = (user: e.user, seconds: (row?.seconds ?? 0) + seconds, running: (row?.running ?? false) || e.isRunning);
        }
        final people = byUser.values.toList()..sort((a, b) => b.seconds - a.seconds);
        final total = _entries.isNotEmpty ? people.fold<int>(0, (sum, p) => sum + p.seconds) : task.liveSpent(now);

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.lg)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.running ? l10n.taskYourTimer : l10n.taskTimeSpent, style: AppText.caption.copyWith(color: c.textMuted)),
                        const SizedBox(height: 2),
                        Text(
                          task.running ? stopwatchLabel(task.liveSession(now)) : spentLabel(l10n, total),
                          style: AppText.h2.copyWith(color: task.running ? c.accent : c.textStrong),
                        ),
                        if (task.running) Text(l10n.taskTotalSpent(spentLabel(l10n, total)), style: AppText.small.copyWith(color: c.textMuted)),
                      ],
                    ),
                  ),
                  if (_canTrack && (task.running || !_closed))
                    AppButton(
                      label: task.running ? l10n.taskPause : (task.timeSpent > 0 ? l10n.taskResume : l10n.commonStart),
                      icon: task.running ? AppIcons.pause : AppIcons.play,
                      variant: task.running ? AppButtonVariant.secondary : AppButtonVariant.primary,
                      loading: _busy,
                      onPressed: canPress ? _toggleTimer : null,
                    ),
                ],
              ),
              if (blocked.isNotEmpty && !task.running && _canTrack) ...[
                const SizedBox(height: 8),
                Text(blocked, style: AppText.small.copyWith(color: c.textMuted)),
              ],
              if (people.isNotEmpty) ...[
                const SizedBox(height: 10),
                Divider(height: 1, color: c.borderSoft),
                const SizedBox(height: 6),
                for (final p in people)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        UserAvatar(name: p.user.name, photo: p.user.photo, size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            p.user.id == widget.meId ? l10n.commonYou : p.user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body.copyWith(color: c.textSecondary),
                          ),
                        ),
                        if (p.running)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsetsDirectional.only(end: 8),
                            decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                          ),
                        Text(
                          spentLabel(l10n, p.seconds),
                          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                        ),
                      ],
                    ),
                  ),
              ] else if (_entriesLoaded && _entries.isEmpty) ...[
                const SizedBox(height: 8),
                Text(l10n.taskNoTimeTracked, style: AppText.small.copyWith(color: c.textMuted)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.md)),
      child: Row(
        children: [
          AppIcon(icon, size: 14, strokeWidth: 1.9, color: c.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppText.caption.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}
