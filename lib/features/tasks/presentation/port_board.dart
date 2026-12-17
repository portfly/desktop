import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/display.dart';
import '../../../l10n/l10n.dart';
import '../data/task_models.dart';
import 'board_card.dart';
import 'task_labels.dart';
import 'task_marks.dart';
import 'task_row.dart';

const _minColumnWidth = 280.0;
const _fade = 28.0;
const _phoneColumnShare = 0.84;
const _columnGap = 12.0;
const _scrollEdge = 72.0;
const _scrollSpeed = 14.0;
const _touchDelay = Duration(milliseconds: 180);
const _fallbackCardHeight = 96.0;
const _frame = Duration(milliseconds: 16);

/// Kanban taxta: vazifa sudrab ustunlar orasida va ustun ichida ko'chiriladi, chetga yetganda taxta o'zi aylanadi.
class PortBoard extends StatefulWidget {
  const PortBoard({
    super.key,
    required this.tasksIn,
    required this.canMove,
    required this.canReorder,
    required this.manage,
    required this.onOpen,
    required this.onMove,
    required this.onPlace,
    required this.emptyText,
    this.onSort,
  });

  final List<TaskItem> Function(TaskGroup group) tasksIn;
  final bool Function(TaskItem task) canMove;
  final bool canReorder;
  final bool manage;
  final ValueChanged<TaskItem> onOpen;
  final void Function(TaskItem task, TaskGroup group) onMove;
  final void Function(TaskItem task, TaskGroup group, int index) onPlace;
  final String Function(TaskGroup group) emptyText;
  final ValueChanged<TaskGroup>? onSort;

  @override
  State<PortBoard> createState() => _PortBoardState();
}

class _PortBoardState extends State<PortBoard> {
  final _horizontal = ScrollController();
  final _vertical = {for (final group in TaskGroup.values) group: ScrollController()};
  final _cards = <int, GlobalKey>{};
  TaskItem? _dragging;
  double _draggedHeight = _fallbackCardHeight;
  TaskGroup? _targetGroup;
  int _targetIndex = 0;
  Offset? _pointer;
  Timer? _scroller;

  @override
  void dispose() {
    _scroller?.cancel();
    _horizontal.dispose();
    for (final controller in _vertical.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<TaskItem> _rest(TaskGroup group) => [
    for (final task in widget.tasksIn(group))
      if (task.id != _dragging?.id) task,
  ];

  void _start(TaskItem task) {
    final height = _cards[task.id]?.currentContext?.size?.height;
    setState(() {
      _dragging = task;
      _draggedHeight = height ?? _fallbackCardHeight;
    });
    _scroller?.cancel();
    _scroller = Timer.periodic(_frame, (_) => _autoScroll());
  }

  void _end() {
    if (_dragging == null) return;
    _scroller?.cancel();
    _scroller = null;
    _pointer = null;
    if (mounted) {
      setState(() {
        _dragging = null;
        _targetGroup = null;
      });
    }
  }

  void _hover(TaskGroup group, Offset pointer) {
    final rest = _rest(group);
    var index = rest.length;
    if (widget.canReorder) {
      for (var i = 0; i < rest.length; i++) {
        final box = _cards[rest[i].id]?.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.attached) continue;
        if (pointer.dy < box.localToGlobal(Offset.zero).dy + box.size.height / 2) {
          index = i;
          break;
        }
      }
    }
    if (group != _targetGroup || index != _targetIndex) {
      setState(() {
        _targetGroup = group;
        _targetIndex = index;
      });
    }
  }

  void _accept(TaskItem task, TaskGroup group) {
    final index = _targetGroup == group ? _targetIndex : _rest(group).length;
    widget.onPlace(task, group, index);
  }

  void _autoScroll() {
    final pointer = _pointer;
    final box = context.findRenderObject() as RenderBox?;
    if (pointer == null || box == null || !box.attached) return;
    final local = box.globalToLocal(pointer);
    _nudge(_horizontal, _speed(local.dx, box.size.width));
    final group = _targetGroup;
    if (group != null) _nudge(_vertical[group]!, _speed(local.dy, box.size.height));
  }

  double _speed(double position, double extent) {
    if (position < _scrollEdge) return -_scrollSpeed;
    if (position > extent - _scrollEdge) return _scrollSpeed;
    return 0;
  }

  void _nudge(ScrollController controller, double delta) {
    if (delta == 0 || !controller.hasClients) return;
    final position = controller.position;
    controller.jumpTo((position.pixels + delta).clamp(position.minScrollExtent, position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.boardWide;
    return LayoutBuilder(
      builder: (context, box) {
        final available = box.maxWidth - 32;
        final fitted = (available - _columnGap * (TaskGroup.values.length - 1)) / TaskGroup.values.length;
        final width = wide ? (fitted < _minColumnWidth ? _minColumnWidth : fitted) : box.maxWidth * _phoneColumnShare;
        return Listener(
          onPointerUp: (_) => Timer.run(_end),
          onPointerCancel: (_) => Timer.run(_end),
          child: Scrollbar(
            controller: _horizontal,
            thumbVisibility: wide,
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                height: box.maxHeight - 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, group) in TaskGroup.values.indexed) ...[
                      if (index > 0) const SizedBox(width: _columnGap),
                      SizedBox(width: width, child: _column(group, width)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _column(TaskGroup group, double width) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = taskGroupColor(group);
    final tasks = widget.tasksIn(group);
    return DragTarget<TaskItem>(
      onWillAcceptWithDetails: (details) => widget.canMove(details.data) && TaskGroup.targets(manage: widget.manage).contains(group),
      onMove: (details) => _hover(group, details.offset),
      onLeave: (_) {
        if (_targetGroup == group) setState(() => _targetGroup = null);
      },
      onAcceptWithDetails: (details) => _accept(details.data, group),
      builder: (context, candidates, _) {
        final hover = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: AppDurations.fast,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: hover ? color.withValues(alpha: 0.10) : c.surface2,
            borderRadius: AppRadius.all(AppRadius.xl),
            border: Border.all(color: hover ? color : c.borderSoft, width: hover ? 1.5 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: color, borderRadius: AppRadius.all(AppRadius.sm)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(groupIcon(group), size: 14, strokeWidth: 2.2, color: AppColors.white),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      l10n.groupLabel(group),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.small.copyWith(fontWeight: FontWeight.w700, color: AppColors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CountBadge('${tasks.length}'),
                        ],
                      ),
                    ),
                    if (widget.onSort != null && tasks.length > 1) SortByPriorityButton(onPressed: () => widget.onSort!(group)),
                  ],
                ),
              ),
              Expanded(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: _fadeBottom,
                  child: SingleChildScrollView(
                    controller: _vertical[group],
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, _fade),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [..._cardsOf(group, tasks, width), if (tasks.isEmpty && _targetGroup != group) _empty(group)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Shader _fadeBottom(Rect rect) {
    final solid = rect.height <= _fade ? 0.0 : (rect.height - _fade) / rect.height;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
      stops: [0, solid, 1],
    ).createShader(rect);
  }

  Widget _empty(TaskGroup group) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
      child: Text(
        widget.emptyText(group),
        textAlign: TextAlign.center,
        style: AppText.caption.copyWith(color: c.textDim),
      ),
    );
  }

  List<Widget> _cardsOf(TaskGroup group, List<TaskItem> tasks, double width) {
    final slot = _targetGroup == group ? _targetIndex : -1;
    final items = <Widget>[];
    var index = 0;
    for (final task in tasks) {
      if (task.id == _dragging?.id) {
        items.add(_card(task, width));
        continue;
      }
      if (index == slot) items.add(_slot(group));
      items.add(_card(task, width));
      index++;
    }
    if (index == slot) items.add(_slot(group));
    return items;
  }

  Widget _slot(TaskGroup group) {
    final color = taskGroupColor(group);
    return Container(
      key: const ValueKey('slot'),
      height: _draggedHeight,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.all(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
    );
  }

  Widget _card(TaskItem task, double width) {
    final card = Padding(
      key: _cards.putIfAbsent(task.id, GlobalKey.new),
      padding: const EdgeInsets.only(bottom: 8),
      child: BoardCard(
        task: task,
        manage: widget.manage,
        onOpen: () => widget.onOpen(task),
        onMove: widget.canMove(task) ? (group) => widget.onMove(task, group) : null,
      ),
    );
    if (!widget.canMove(task)) return card;
    final feedback = _Feedback(task: task, width: width - 20);
    void update(DragUpdateDetails details) => _pointer = details.globalPosition;
    if (context.hasPrecisePointer) {
      return Draggable<TaskItem>(
        key: ValueKey(task.id),
        data: task,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback,
        childWhenDragging: const SizedBox.shrink(),
        onDragStarted: () => _start(task),
        onDragUpdate: update,
        onDragEnd: (_) => _end(),
        child: card,
      );
    }
    return LongPressDraggable<TaskItem>(
      key: ValueKey(task.id),
      data: task,
      delay: _touchDelay,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: feedback,
      childWhenDragging: const SizedBox.shrink(),
      onDragStarted: () => _start(task),
      onDragUpdate: update,
      onDragEnd: (_) => _end(),
      child: card,
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.task, required this.width});

  final TaskItem task;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: Colors.transparent,
      child: Transform.translate(
        offset: Offset(-width / 2, -32),
        child: Transform.rotate(
          angle: 0.03,
          child: Container(
            width: width,
            decoration: BoxDecoration(
              borderRadius: AppRadius.all(AppRadius.lg),
              boxShadow: [BoxShadow(color: c.shadow.withValues(alpha: 0.28), blurRadius: 22, offset: const Offset(0, 10))],
            ),
            child: BoardCard(task: task, onOpen: () {}),
          ),
        ),
      ),
    );
  }
}
