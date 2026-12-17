import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/layout/toolbar_density.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../../ports/presentation/widgets/port_layout.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'pick_sheet.dart';
import 'task_marks.dart';

/// Tez qo'shish: title + ixtiyoriy ijrochilar (bir nechta, odatda bo'sh); qolgani standart (Medium, Task).
/// Tasks'da To do'ga, [backlog] bo'lsa backlog'ga tushadi. Tanlovlar maydon ichida: kompyuterda doim, telefonda yozishni boshlaganda.
class TaskQuickAdd extends StatefulWidget {
  const TaskQuickAdd({super.key, required this.api, required this.ports, required this.portId, required this.onCreated, this.onPort, this.backlog = false});

  final TasksApi api;
  final List<PortRef> ports;
  final int? portId;
  final ValueChanged<TaskItem> onCreated;
  final ValueChanged<int>? onPort;
  final bool backlog;

  @override
  State<TaskQuickAdd> createState() => _TaskQuickAddState();
}

class _TaskQuickAddState extends State<TaskQuickAdd> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _busy = false;
  List<int> _assignees = const [];

  PortRef? get _port {
    for (final p in widget.ports) {
      if (p.id == widget.portId) return p;
    }
    return null;
  }

  List<Person> get _people => [for (final m in _port?.team ?? const <TeamMember>[]) m.user];

  List<Person> get _chosen => [
    for (final p in _people)
      if (_assignees.contains(p.id)) p,
  ];

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    _text.addListener(_refresh);
  }

  @override
  void didUpdateWidget(covariant TaskQuickAdd old) {
    super.didUpdateWidget(old);
    if (old.portId != widget.portId) _assignees = [for (final p in _chosen) p.id];
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  Future<void> _submit([String? _]) async {
    final title = _text.text.trim();
    final port = widget.portId;
    if (title.isEmpty || port == null || _busy) return;
    setState(() => _busy = true);
    TaskItem? created;
    await runAction(
      context,
      () async => created = await widget.api.create(
        TaskDraft(
          portId: port,
          title: title,
          desc: '',
          type: TaskType.task,
          priority: TaskPriority.medium,
          level: TaskLevel.normal,
          assigneeIds: _assignees,
          backlog: widget.backlog,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (created != null) _text.clear();
    });
    _focus.requestFocus();
    if (created != null) {
      widget.onCreated(created!);
      showToast(context, context.l10n.taskAdded(created!.key), tone: ToastTone.success);
    }
  }

  Future<void> _pickPort() async {
    final id = await pickOne<int>(
      context,
      title: context.l10n.commonPort,
      selected: widget.portId,
      options: [for (final p in widget.ports) PickOption(value: p.id, label: p.name)],
    );
    if (id != null && mounted) widget.onPort?.call(id);
  }

  Future<void> _pickAssignees() async {
    final port = _port;
    if (port == null) return;
    final chosen = await pickMany<int>(
      context,
      title: context.l10n.taskFieldAssignees,
      selected: _assignees,
      options: [
        for (final m in port.team)
          PickOption(
            value: m.user.id,
            label: m.user.name,
            hint: m.title.isNotEmpty ? m.title : null,
            leading: UserAvatar(name: m.user.name, photo: m.user.photo, size: 28),
          ),
      ],
    );
    if (chosen != null && mounted) setState(() => _assignees = chosen);
  }

  Widget _pick({required String tooltip, required Widget icon, required bool set, VoidCallback? onTap}) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: tooltip,
      tooltip: tooltip,
      builder: (context, s) => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 38, minHeight: kTouchTarget),
        child: Center(
          widthFactor: 1,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            constraints: const BoxConstraints(minWidth: 34),
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: s.active || set ? c.surface2 : null, borderRadius: AppRadius.all(ToolbarDensity.radius)),
            child: icon,
          ),
        ),
      ),
    );
  }

  List<Widget> _picks(BuildContext context, PortRef? port) {
    final l10n = context.l10n;
    final c = context.colors;
    final chosen = _chosen;
    return [
      if (widget.onPort != null && widget.ports.length > 1 && port != null)
        _pick(
          tooltip: '${l10n.commonPort}: ${port.name}',
          icon: PortLogo(name: port.name, id: port.id, size: 24),
          set: false,
          onTap: _pickPort,
        ),
      _pick(
        tooltip: '${l10n.taskFieldAssignees}: ${chosen.isEmpty ? l10n.taskUnassigned : chosen.map((p) => p.name).join(', ')}',
        icon: chosen.isEmpty ? AppIcon(AppIcons.user, size: 16, strokeWidth: 1.8, color: c.textMuted) : AssigneeStack(people: chosen, size: 22),
        set: chosen.isNotEmpty,
        onTap: _people.isEmpty ? null : _pickAssignees,
      ),
      Container(width: 1, height: 20, margin: const EdgeInsets.symmetric(horizontal: 4), color: c.border),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final typed = _text.text.trim().isNotEmpty;
    final open = !context.screenSize.isCompact || _focus.hasFocus || typed;
    return AppTextField(
      background: c.surface,
      controller: _text,
      focusNode: _focus,
      icon: AppIcons.plus,
      hint: l10n.taskQuickAddHint,
      textInputAction: TextInputAction.done,
      onSubmitted: _submit,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 4, 0),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (open) ..._picks(context, _port),
          if (_busy)
            Padding(
              padding: const EdgeInsets.all(13),
              child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: c.accent)),
            )
          else
            Pressable(
              onTap: _submit,
              semanticLabel: l10n.taskCreate,
              tooltip: l10n.taskCreate,
              builder: (context, s) => SizedBox.square(
                dimension: 44,
                child: Center(child: AppIcon(AppIcons.arrowRight, size: 18, strokeWidth: 2, color: s.active || typed ? c.accent : c.textMuted)),
              ),
            ),
        ],
      ),
    );
  }
}
