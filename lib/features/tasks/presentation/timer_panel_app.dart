import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/platform/mini_window.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../application/task_time.dart';
import '../application/timer_panel_state.dart';
import 'task_marks.dart';

const _rest = 0.0;
const _awake = 1.0;
const _intro = Duration(milliseconds: 2500);
const _long = Duration(hours: 8);
const _compactHeight = 80.0;
const _listHeight = 170.0;

/// Panelcha o'z dvigatelida ishga tushadi (main.dart, --mini-panel): faqat ko'rsatadi, ishni asosiy ilova qiladi.
void runTimerPanel() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TimerPanelApp());
}

class TimerPanelApp extends StatefulWidget {
  const TimerPanelApp({super.key, this.channel = miniChannel});

  final MethodChannel channel;

  @override
  State<TimerPanelApp> createState() => _TimerPanelAppState();
}

class _TimerPanelAppState extends State<TimerPanelApp> {
  TimerPanelState? _state;

  @override
  void initState() {
    super.initState();
    widget.channel.setMethodCallHandler(_onCall);
    _post({'type': 'ready'});
  }

  Future<void> _onCall(MethodCall call) async {
    final args = call.arguments;
    if (call.method != 'post' || args is! Map || args['type'] != 'state') return;
    setState(() => _state = TimerPanelState.fromJson(args.cast<String, Object?>()));
  }

  void _post(MiniMessage message) => unawaited(_invoke('post', message));

  Future<void> _invoke(String method, [Object? arguments]) async {
    try {
      await widget.channel.invokeMethod<void>(method, arguments);
    } catch (e) {
      debugPrint('TimerPanel: $e');
    }
  }

  @override
  void dispose() {
    widget.channel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    if (state == null) return const SizedBox.shrink();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(state.locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: TimerPanelView(state: state, onPost: _post, onWindow: _invoke),
    );
  }
}

class TimerPanelView extends StatefulWidget {
  const TimerPanelView({super.key, required this.state, required this.onPost, required this.onWindow});

  final TimerPanelState state;
  final ValueChanged<MiniMessage> onPost;
  final Future<void> Function(String method, [Object? arguments]) onWindow;

  @override
  State<TimerPanelView> createState() => _TimerPanelViewState();
}

class _TimerPanelViewState extends State<TimerPanelView> with SingleTickerProviderStateMixin {
  static final _manualResize = defaultTargetPlatform == TargetPlatform.macOS;
  static final _windows = defaultTargetPlatform == TargetPlatform.windows;

  late final _fade = AnimationController(vsync: this, duration: AppDurations.fast, value: _awake);
  bool _hover = false;
  bool _waking = true;
  Timer? _wake;
  Offset _resize = Offset.zero;

  @override
  void initState() {
    super.initState();
    _wake = Timer(_intro, () {
      _waking = false;
      _settle();
    });
  }

  void _settle() => _fade.animateTo(_hover || _waking ? _awake : _rest);

  void _setHover(bool value) {
    setState(() => _hover = value);
    _settle();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  void _post(String type, [int? task]) => widget.onPost({'type': type, 'task': ?task});

  @override
  void dispose() {
    _wake?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = AppRadius.all(_windows ? 8 : AppRadius.lg);
    final tint = dark ? const Color(0xFF15141B) : AppColors.white;
    final edge = AppColors.white.withValues(alpha: dark ? 0.14 : 0.7);
    return Material(
      type: MaterialType.transparency,
      child: MouseRegion(
        onEnter: (_) => _setHover(true),
        onExit: (_) => _setHover(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (_) => unawaited(widget.onWindow('drag')),
          child: AnimatedBuilder(
            animation: _fade,
            builder: (context, child) => DecoratedBox(
              decoration: BoxDecoration(
                color: tint.withValues(alpha: _glass(dark) + (_solid(dark) - _glass(dark)) * _fade.value),
                borderRadius: radius,
                border: Border.all(color: edge),
              ),
              child: child,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, box) => LiveClock(
                        active: widget.state.running,
                        builder: (context, now) => _Body(state: widget.state, now: now, size: box.biggest, hover: _hover, onPost: _post),
                      ),
                    ),
                  ),
                  if (_hover) PositionedDirectional(end: 0, bottom: 0, child: _grip(c.textMuted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static double _glass(bool dark) => dark ? 0.6 : 0.45;

  static double _solid(bool dark) => dark ? 0.94 : 0.92;

  Widget _grip(Color color) => MouseRegion(
    cursor: _rtl ? SystemMouseCursors.resizeDownLeft : SystemMouseCursors.resizeDownRight,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) {
        _resize = Offset.zero;
        if (!_manualResize) unawaited(widget.onWindow('resize', _rtl));
      },
      onPanUpdate: _manualResize
          ? (details) {
              _resize += details.delta;
              unawaited(widget.onWindow('resizeBy', {'dx': _resize.dx, 'dy': _resize.dy, 'rtl': _rtl}));
            }
          : null,
      onPanEnd: _manualResize ? (_) => unawaited(widget.onWindow('resizeEnd')) : null,
      child: SizedBox.square(
        dimension: 22,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 5, bottom: 5),
          child: CustomPaint(painter: _GripPainter(color, rtl: _rtl)),
        ),
      ),
    ),
  );
}

class _GripPainter extends CustomPainter {
  _GripPainter(this.color, {required this.rtl});

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final d in const [4.0, 8.0]) {
      final corner = rtl ? Offset(0, size.height) : Offset(size.width, size.height);
      final side = rtl ? 1.0 : -1.0;
      canvas.drawLine(corner + Offset(side * d, 0), corner + Offset(0, -d), paint);
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color || old.rtl != rtl;
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.now, required this.size, required this.hover, required this.onPost});

  final TimerPanelState state;
  final DateTime now;
  final Size size;
  final bool hover;
  final void Function(String type, [int? task]) onPost;

  @override
  Widget build(BuildContext context) {
    final compact = size.height < _compactHeight;
    final list = size.height >= _listHeight;
    final head = _Head(state: state, now: now, compact: compact, hover: hover, width: size.width, onPost: onPost);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14, compact ? 6 : 12, 10, compact ? 6 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (list)
            head
          else
            Expanded(
              child: Align(alignment: AlignmentDirectional.centerStart, child: head),
            ),
          if (list) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: context.colors.border),
            const SizedBox(height: 8),
            Text(
              context.l10n.timerPanelMyTasks,
              style: AppText.small.copyWith(color: context.colors.textMuted, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: state.tasks.isEmpty
                  ? Center(
                      child: Text(context.l10n.timerPanelNoTasks, style: AppText.small.copyWith(color: context.colors.textMuted)),
                    )
                  : ListView(
                      padding: EdgeInsets.zero,
                      children: [for (final task in state.tasks) _Row(task: task, state: state, now: now, onPost: onPost)],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.state, required this.now, required this.compact, required this.hover, required this.width, required this.onPost});

  final TimerPanelState state;
  final DateTime now;
  final bool compact;
  final bool hover;
  final double width;
  final void Function(String type, [int? task]) onPost;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final current = state.current;
    final seconds = state.seconds(now);
    final long = state.running && seconds >= _long.inSeconds;
    final timeColor = !state.running
        ? c.textMuted
        : long
        ? c.dangerText
        : c.textStrong;
    final busy = current != null && state.busy == current.id;
    final buttons = <Widget>[
      if (current != null)
        _IconButton(
          icon: state.running ? AppIcons.pause : AppIcons.play,
          label: state.running ? l10n.taskPause : l10n.taskResume,
          primary: true,
          busy: busy,
          onTap: state.busy != null ? null : () => onPost(state.running ? 'pause' : 'start', current.id),
        ),
      if (current != null && width >= 300) _IconButton(icon: AppIcons.externalLink, label: l10n.timerPanelOpen, onTap: () => onPost('open', current.id)),
      if (width >= 250) _IconButton(icon: AppIcons.x, label: l10n.close, onTap: () => onPost('close')),
    ];
    final subtitle = state.error ?? (current == null ? '' : '${current.key}  ${current.title}');
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: state.running ? c.dangerText : c.textMuted, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        stopwatchLabel(seconds),
                        textDirection: TextDirection.ltr,
                        style: AppText.h1.copyWith(fontSize: compact ? 24 : 30, color: timeColor, height: 1),
                      ),
                    ),
                  ),
                  if (!state.running && !compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      l10n.timerPanelPaused,
                      style: AppText.small.copyWith(color: c.textMuted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
              if (!compact && subtitle.isNotEmpty) ...[
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: state.error != null ? c.dangerText : c.textSecondary, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
        if (hover) ...[const SizedBox(width: 6), for (final b in buttons) b],
      ],
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.label, required this.onTap, this.primary = false, this.busy = false});

  final AppIcons icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = primary ? AppColors.white : c.textSecondary;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, s) => SizedBox.square(
        dimension: 44,
        child: Center(
          child: AnimatedContainer(
            duration: AppDurations.fast,
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primary ? (s.active ? c.accentHover : c.accent) : (s.active ? c.surface3 : c.surface2),
              borderRadius: AppRadius.all(AppRadius.sm),
            ),
            alignment: Alignment.center,
            child: busy ? SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: fg)) : AppIcon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.task, required this.state, required this.now, required this.onPost});

  final PanelTask task;
  final TimerPanelState state;
  final DateTime now;
  final void Function(String type, [int? task]) onPost;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final current = state.current?.id == task.id;
    final running = current && state.running;
    final spent = state.spent(task, now);
    final busy = state.busy == task.id;
    final label = running ? l10n.taskPause : (task.spent > 0 ? l10n.taskResume : l10n.commonStart);
    return Pressable(
      onTap: () => onPost('open', task.id),
      semanticLabel: '${task.key} ${task.title}',
      builder: (context, s) => AnimatedContainer(
        duration: AppDurations.fast,
        height: 48,
        decoration: BoxDecoration(
          color: current
              ? c.accentTint
              : s.active
              ? c.surface2
              : null,
          borderRadius: AppRadius.all(AppRadius.sm),
        ),
        child: Row(
          children: [
            Pressable(
              onTap: state.busy != null ? null : () => onPost(running ? 'pause' : 'start', task.id),
              semanticLabel: label,
              builder: (context, p) => SizedBox.square(
                dimension: 44,
                child: Center(
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: current ? c.accent : (p.active ? c.surface4 : c.surface3), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: busy
                        ? SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: current ? AppColors.white : c.textSecondary))
                        : AppIcon(running ? AppIcons.pause : AppIcons.play, size: 14, color: current ? AppColors.white : c.textSecondary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.textStrong, fontWeight: FontWeight.w600, height: 1.2),
                  ),
                  Text(
                    task.port.isEmpty ? task.key : '${task.key} · ${task.port}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small.copyWith(color: c.textMuted, height: 1.3),
                  ),
                ],
              ),
            ),
            if (spent > 0)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
                child: Text(
                  stopwatchLabel(spent),
                  textDirection: TextDirection.ltr,
                  style: AppText.small.copyWith(color: current ? c.link : c.textMuted, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
