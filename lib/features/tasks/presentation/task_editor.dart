import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../../messages/application/chat_clipboard.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'pick_sheet.dart';
import 'task_images.dart';
import 'task_labels.dart';
import 'task_marks.dart';

const _twoColumnWidth = 640.0;
const _sideWidth = 384.0;

Future<TaskItem?> showTaskEditor(
  BuildContext context, {
  required TasksApi api,
  required List<PortRef> ports,
  required int meId,
  TaskItem? task,
  int? portId,
  bool backlog = false,
  bool lockPort = false,
  VoidCallback? onDeleted,
}) {
  return showAppModal<TaskItem>(
    context,
    size: ModalSize.lg,
    builder: (ctx) => TaskEditor(api: api, ports: ports, meId: meId, task: task, portId: portId, backlog: backlog, lockPort: lockPort, onDeleted: onDeleted),
  );
}

class TaskEditor extends StatefulWidget {
  const TaskEditor({
    super.key,
    required this.api,
    required this.ports,
    required this.meId,
    this.task,
    this.portId,
    this.backlog = false,
    this.lockPort = false,
    this.onDeleted,
  });

  final TasksApi api;
  final List<PortRef> ports;
  final int meId;
  final TaskItem? task;
  final int? portId;
  final bool backlog;
  final bool lockPort;

  /// Berilsa, tahrirlashda chap pastda Delete chiqadi; o'chirilgach editor yopiladi va shu chaqiriladi.
  final VoidCallback? onDeleted;

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  late final TextEditingController _title = TextEditingController(text: widget.task?.title ?? '');
  late final TextEditingController _desc = TextEditingController(text: widget.task?.desc ?? '');
  late PortRef? _port = _initialPort();
  late TaskType _type = widget.task?.type ?? TaskType.task;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  late TaskLevel _level = widget.task?.level ?? TaskLevel.normal;
  late bool _backlog = widget.task?.backlog ?? widget.backlog;
  late List<int> _assignees = _initialAssignees();
  late List<TaskImage> _images = [...?widget.task?.images];
  final List<int> _removedImages = [];
  List<String> _newImages = [];
  bool _busy = false;

  bool get _editing => widget.task != null;

  PortRef? _initialPort() {
    final wanted = widget.task?.portId ?? widget.portId;
    for (final p in widget.ports) {
      if (p.id == wanted) return p;
    }
    return widget.ports.isEmpty ? null : widget.ports.first;
  }

  List<int> _initialAssignees() {
    final task = widget.task;
    if (task != null) return [for (final a in task.assignees) a.id];
    final team = _port?.team ?? const [];
    return team.any((m) => m.user.id == widget.meId) ? [widget.meId] : [];
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  bool get _valid => _title.text.trim().isNotEmpty && _port != null;

  Future<void> _pickPort() async {
    final l10n = context.l10n;
    final id = await pickOne<int>(
      context,
      title: l10n.commonPort,
      selected: _port?.id,
      options: [for (final p in widget.ports) PickOption(value: p.id, label: p.name)],
    );
    if (id == null || !mounted) return;
    final port = widget.ports.firstWhere((p) => p.id == id);
    final team = {for (final m in port.team) m.user.id};
    setState(() {
      _port = port;
      final kept = _assignees.where(team.contains).toList();
      _assignees = kept.isNotEmpty ? kept : (team.contains(widget.meId) ? [widget.meId] : []);
    });
  }

  Future<void> _pickAssignees() async {
    final port = _port;
    if (port == null) return;
    final l10n = context.l10n;
    final chosen = await pickMany<int>(
      context,
      title: l10n.taskFieldAssignees,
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

  void _addImages(List<String> paths) {
    final free = taskMaxImages - _images.length - _newImages.length;
    if (paths.length > free) showToast(context, context.l10n.taskImagesLimit('$taskMaxImages'), tone: ToastTone.error);
    setState(() => _newImages = {..._newImages, ...paths.take(free)}.toList());
  }

  Future<void> _pickImages() async {
    final files = await openFiles(acceptedTypeGroups: [imageTypeGroup(context.l10n.chatImages)]);
    if (files.isNotEmpty && mounted) _addImages([for (final f in files) f.path]);
  }

  Future<void> _paste() async {
    if (_busy) return;
    final content = await readClipboard();
    final text = content.isBitmap ? (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '' : '';
    if (!mounted) return;
    if (content.images.isNotEmpty && text.isEmpty) return _addImages(content.images);
    if (content.files.isNotEmpty) return showToast(context, context.l10n.taskImagesOnly, tone: ToastTone.error);
    final field = primaryFocus?.context;
    if (field != null && field.mounted) Actions.maybeInvoke(field, const PasteTextIntent(SelectionChangedCause.keyboard));
  }

  void _removeImage(TaskImage image) => setState(() {
    _images = [
      for (final i in _images)
        if (i.id != image.id) i,
    ];
    _removedImages.add(image.id);
  });

  /// Vazifa saqlangandan keyin: olib tashlangan rasmlar o'chadi, yangilari yuklanadi. Xato vazifani bekor qilmaydi — oxirgi sababi qaytadi.
  Future<(TaskItem, ApiException?)> _syncImages(TaskItem task) async {
    var images = task.images;
    ApiException? problem;
    for (final id in _removedImages) {
      try {
        await widget.api.deleteImage(task.id, id);
        images = [
          for (final i in images)
            if (i.id != id) i,
        ];
      } on ApiException catch (e) {
        problem = e;
      }
    }
    for (final path in _newImages) {
      try {
        images = [...images, await widget.api.addImage(task.id, path)];
      } on ApiException catch (e) {
        problem = e;
      }
    }
    return (task.withImages(images), problem);
  }

  Future<void> _submit() async {
    final port = _port;
    if (!_valid || _busy || port == null) return;
    final draft = TaskDraft(
      portId: port.id,
      title: _title.text.trim(),
      desc: _desc.text.trim(),
      type: _type,
      priority: _priority,
      level: _level,
      assigneeIds: _assignees,
      backlog: _backlog,
    );
    setState(() => _busy = true);
    TaskItem? saved;
    ApiException? problem;
    final ok = await runAction(context, () async {
      final task = _editing ? await widget.api.update(widget.task!.id, draft.body) : await widget.api.create(draft);
      (saved, problem) = await _syncImages(task);
    });
    if (!mounted) return;
    if (ok && saved != null) {
      if (problem != null) {
        final l10n = context.l10n;
        final reason = errorText(l10n, problem!);
        showToast(context, _editing ? l10n.taskSavedImagesFailed(reason) : l10n.taskCreatedImagesFailed(saved!.key, reason), tone: ToastTone.error);
      }
      Navigator.pop(context, saved);
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final task = widget.task;
    if (task == null) return;
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.taskDeleteTitle(task.key),
      message: l10n.taskDeleteMessage,
      confirmText: l10n.delete,
      cancelText: l10n.cancel,
      danger: true,
      math: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final done = await runAction(context, () => widget.api.delete(task.id), success: l10n.taskDeleted);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    Navigator.pop(context);
    widget.onDeleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final port = _port;
    final names = port == null
        ? <String>[]
        : [
            for (final m in port.team)
              if (_assignees.contains(m.user.id)) m.user.name,
          ];

    final modal = AppModal(
      title: _editing ? l10n.taskEditTitle : l10n.commonNewTask,
      subtitle: widget.lockPort && port != null ? port.name : null,
      footer: ModalActions(
        leading: _editing && widget.onDeleted != null
            ? AppButton(label: l10n.delete, icon: AppIcons.trash, variant: AppButtonVariant.dangerSoft, onPressed: _busy ? null : _delete)
            : null,
        children: [
          AppButton.ghost(label: l10n.cancel, onPressed: _busy ? null : () => Navigator.pop(context)),
          AppButton.primary(label: _editing ? l10n.save : l10n.taskCreate, loading: _busy, onPressed: _valid ? _submit : null),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= _twoColumnWidth;
          const gap = SizedBox(height: 14);
          final main = <Widget>[
            AppFormField(
              label: l10n.commonTitle,
              required: true,
              child: AppTextField(
                controller: _title,
                hint: l10n.taskTitleHint,
                autofocus: !_editing,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
              ),
            ),
            gap,
            AppFormField(
              label: l10n.commonDescription,
              child: AppTextField(controller: _desc, hint: l10n.taskDescriptionHint, maxLines: wide ? 10 : 3, textCapitalization: TextCapitalization.sentences),
            ),
            gap,
            AppFormField(
              label: l10n.chatImages,
              hint: l10n.taskImagesHint('$taskMaxImages'),
              child: TaskImages(
                images: _images,
                files: _newImages,
                busy: _busy,
                onAdd: _pickImages,
                onRemove: _removeImage,
                onRemoveFile: (path) => setState(() => _newImages = [..._newImages]..remove(path)),
              ),
            ),
          ];
          final side = <Widget>[
            if (!_editing && !widget.lockPort) ...[
              AppFormField(
                label: l10n.commonPort,
                child: PickerButton(text: port?.name ?? l10n.taskNoPorts, placeholder: port == null, onTap: widget.ports.length > 1 ? _pickPort : null),
              ),
              gap,
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SelectField<TaskType>(
                    label: l10n.commonType,
                    value: _type,
                    values: TaskType.values,
                    labelOf: l10n.typeLabel,
                    markOf: (t) => TypeMark(type: t, size: 15),
                    onChanged: (v) => setState(() => _type = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SelectField<TaskPriority>(
                    label: l10n.commonPriority,
                    value: _priority,
                    values: TaskPriority.values,
                    labelOf: l10n.priorityLabel,
                    markOf: (p) => PriorityMark(priority: p, size: 15),
                    onChanged: (v) => setState(() => _priority = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SelectField<TaskLevel>(
                    label: l10n.taskFieldLevel,
                    value: _level,
                    values: TaskLevel.values,
                    labelOf: l10n.levelLabel,
                    markOf: (v) => LevelMark(level: v, size: 15),
                    onChanged: (v) => setState(() => _level = v),
                  ),
                ),
              ],
            ),
            gap,
            AppFormField(
              label: l10n.taskFieldAssignees,
              child: PickerButton(
                text: names.isEmpty ? l10n.taskUnassigned : names.join(', '),
                placeholder: names.isEmpty,
                icon: AppIcons.users,
                onTap: port == null ? null : _pickAssignees,
              ),
            ),
            gap,
            AppFormField(
              label: l10n.taskFieldPlace,
              hint: _backlog ? l10n.taskPlaceBacklogHint : l10n.taskPlaceBoardHint,
              child: SegmentedControl<bool>(
                value: _backlog,
                onChanged: (v) => setState(() => _backlog = v),
                style: SegmentedStyle.raised,
                expand: true,
                options: [
                  ChoiceOption(value: false, label: l10n.navTasks, icon: AppIcons.columns),
                  ChoiceOption(value: true, label: l10n.commonBacklog, icon: AppIcons.list),
                ],
              ),
            ),
            if (!_editing && widget.ports.isEmpty) ...[gap, Text(l10n.taskNoPortsHint, style: AppText.caption.copyWith(color: c.textMuted))],
          ];
          if (!wide) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...main, gap, ...side]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: main),
              ),
              const SizedBox(width: 24),
              SizedBox(
                width: _sideWidth,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: side),
              ),
            ],
          );
        },
      ),
    );
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.keyV, control: true): _paste, const SingleActivator(LogicalKeyboardKey.keyV, meta: true): _paste},
      child: FocusScope(autofocus: true, child: modal),
    );
  }
}

/// Yonma-yon turadigan ixcham select: tanlov ro'yxati modalda ochiladi.
class _SelectField<T> extends StatelessWidget {
  const _SelectField({required this.label, required this.value, required this.values, required this.labelOf, required this.markOf, required this.onChanged});

  final String label;
  final T value;
  final List<T> values;
  final String Function(T) labelOf;
  final Widget Function(T) markOf;
  final ValueChanged<T> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await pickOne<T>(
      context,
      title: label,
      selected: value,
      options: [for (final v in values) PickOption(value: v, label: labelOf(v), leading: markOf(v))],
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppFormField(
      label: label,
      child: PickerButton(text: labelOf(value), leading: markOf(value), dense: true, onTap: () => _pick(context)),
    );
  }
}
