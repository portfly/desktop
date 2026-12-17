import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/icons/app_icon.dart';
import '../../core/layout/breakpoints.dart';
import '../../core/layout/toolbar_density.dart';
import '../../core/network/live_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/board.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/pressable.dart';
import '../../features/ports/presentation/create_port_screen.dart';
import '../../features/tasks/data/tasks_api.dart';
import '../../features/tasks/presentation/board_screen.dart';
import '../../l10n/l10n.dart';
import '../app_services.dart';
import 'app_scaffold.dart';
import 'top_bar_tools.dart';
import 'update_banner.dart';
import 'window_caption.dart';

const _unreadInterval = Duration(seconds: 60);
const _tabChrome = 56.0;
const _navChrome = 360.0;
const _navMaxTextScale = 1.2;
final _tabStyle = AppText.body.copyWith(fontWeight: FontWeight.w600);

typedef _Tab = ({int branch, AppIcons icon, String label, bool dot});

const _boardBranch = 4;

/// Asosiy oyna: telefonda suzuvchi pastki menyu, planshet va desktop'da to'liq kenglikdagi yuqori menyu.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final AppServices _services = AppServicesScope.of(context);
  Timer? _timer;
  StreamSubscription<LiveEvent>? _live;
  StreamSubscription<LiveEvent>? _liveTimers;
  StreamSubscription<LiveEvent>? _liveMessages;
  bool _canBoard = false;

  @override
  void initState() {
    super.initState();
    _services.portsChanged.addListener(_loadBoard);
    _loadBoard();
    _timer = Timer.periodic(_unreadInterval, (_) {
      if (_services.live.connected.value) return;
      _refreshUnread();
      _services.refreshRunningTimers();
    });
    _live = _services.live.of({'notification', 'ready'}).listen((_) => _services.refreshUnreadNotifications());
    _liveMessages = _services.live.of({'message', 'read', 'ready'}).listen((_) => _services.refreshUnreadMessages());
    _liveTimers = _services.live.of({'timer', 'ready'}).listen((_) => _services.refreshRunningTimers());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _services.unreadNotifications.addListener(_onUnread);
      _services.unreadMessages.addListener(_onUnread);
      _services.runningTimers.addListener(_onUnread);
      _refreshUnread();
      _services.refreshRunningTimers();
    });
  }

  void _onUnread() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _live?.cancel();
    _liveTimers?.cancel();
    _liveMessages?.cancel();
    _services.unreadNotifications.removeListener(_onUnread);
    _services.unreadMessages.removeListener(_onUnread);
    _services.runningTimers.removeListener(_onUnread);
    _services.portsChanged.removeListener(_loadBoard);
    super.dispose();
  }

  Future<void> _loadBoard() async {
    try {
      final can = boardPorts(await TasksApi(_services.api).teamPorts()).isNotEmpty;
      if (mounted && can != _canBoard) setState(() => _canBoard = can);
    } catch (_) {
      return;
    }
  }

  void _refreshUnread() {
    _services.refreshUnreadNotifications();
    _services.refreshUnreadMessages();
  }

  void _open(int index) {
    final shell = widget.shell;
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
    _refreshUnread();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <_Tab>[
      (branch: 0, icon: AppIcons.checkCircle, label: l10n.navTasks, dot: _services.myRunningTimer != null),
      (branch: 1, icon: AppIcons.briefcase, label: l10n.navPorts, dot: false),
      (branch: 2, icon: AppIcons.message, label: l10n.navMessages, dot: _services.unreadMessages.value > 0),
      (branch: 3, icon: AppIcons.bell, label: l10n.navNotifications, dot: _services.unreadNotifications.value > 0),
    ];
    final size = context.screenSize;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final current = widget.shell.currentIndex;
    final board = _canBoard && context.boardWide;
    if (current == _boardBranch && !board) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _open(0) : null);
    final top = [tabs.first, if (board) (branch: _boardBranch, icon: AppIcons.columns, label: l10n.taskViewBoard, dot: false), ...tabs.skip(1)];
    return Scaffold(
      body: Column(
        children: [
          if (!size.isCompact)
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: _navMaxTextScale,
              child: _TopNav(tabs: top, current: current, onTap: _open),
            ),
          if (!size.isCompact) const UpdateBanner(),
          Expanded(child: ShellScope(child: widget.shell)),
          if (size.isCompact && !keyboard) const UpdateBanner(),
        ],
      ),
      bottomNavigationBar: size.isCompact && !keyboard
          ? MediaQuery.withClampedTextScaling(
              maxScaleFactor: _navMaxTextScale,
              child: _TabBar(tabs: tabs, current: current, onTap: _open),
            )
          : null,
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.size, this.raised = false});

  final double size;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: () => openCreatePort(context),
      semanticLabel: context.l10n.commonNewPort,
      tooltip: context.l10n.commonNewPort,
      builder: (context, s) => SizedBox.square(
        dimension: size < kTouchTarget ? kTouchTarget : size,
        child: Center(
          child: AnimatedScale(
            duration: AppDurations.fast,
            scale: s.active ? 0.94 : 1,
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: AppRadius.all(size * 0.3),
                boxShadow: raised ? [BoxShadow(color: c.accent.withValues(alpha: 0.28), blurRadius: 12, offset: const Offset(0, 4))] : null,
              ),
              child: AppIcon(AppIcons.plus, size: size * 0.5, strokeWidth: 2.2, color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopNav extends StatelessWidget {
  const _TopNav({required this.tabs, required this.current, required this.onTap});

  final List<_Tab> tabs;
  final int current;
  final ValueChanged<int> onTap;

  bool _labelsFit(BuildContext context, double available) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: _tabStyle),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final tabsWidth = tabs.fold<double>(0, (sum, tab) => sum + measure(tab.label) + _tabChrome);
    return available >= tabsWidth + _navChrome;
  }

  Widget _row(bool full) => LayoutBuilder(
    builder: (context, box) {
      final labels = _labelsFit(context, box.maxWidth);
      final tools = full ? const ToolbarDensity(height: ToolbarDensity.fullscreen, child: TopBarTools()) : const TopBarTools();
      return Row(
        children: [
          BrandLogo(size: full ? 22 : 24, showName: labels),
          SizedBox(width: full ? 14 : 20),
          for (final tab in tabs) _TopTab(tab: tab, active: tab.branch == current, showLabel: labels, compact: full, onTap: () => onTap(tab.branch)),
          const Spacer(),
          tools,
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final controls = windowControlsOf(context);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.borderSoft)),
      ),
      child: SafeArea(
        bottom: false,
        child: WindowCaption(
          height: 52,
          padding: 16,
          child: controls == null ? _row(false) : ListenableBuilder(listenable: controls, builder: (context, _) => _row(controls.fullscreen)),
        ),
      ),
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({required this.tab, required this.active, required this.showLabel, required this.onTap, this.compact = false});

  final _Tab tab;
  final bool active;
  final bool showLabel;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = active ? c.link : c.textMuted;
    return Pressable(
      onTap: onTap,
      semanticLabel: tab.label,
      tooltip: showLabel ? null : tab.label,
      builder: (context, s) {
        final box = AnimatedContainer(
          duration: AppDurations.fast,
          height: compact ? 30 : 36,
          width: showLabel ? null : (compact ? 36 : 44),
          margin: EdgeInsetsDirectional.only(end: compact ? 2 : 6),
          padding: EdgeInsets.symmetric(horizontal: showLabel ? (compact ? 10 : 12) : 0),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: active ? c.accentTint : (s.active ? c.surface2 : null), borderRadius: AppRadius.all(AppRadius.md)),
          child: showLabel
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TabIcon(tab: tab, color: color),
                    SizedBox(width: compact ? 6 : 8),
                    Text(tab.label, maxLines: 1, style: _tabStyle.copyWith(color: active ? c.link : c.textSecondary)),
                  ],
                )
              : _TabIcon(tab: tab, color: color),
        );
        return compact ? TapArea(child: box) : box;
      },
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.tabs, required this.current, required this.onTap});

  final List<_Tab> tabs;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(int i) => Expanded(
      child: _TabItem(tab: tabs[i], active: tabs[i].branch == current, onTap: () => onTap(tabs[i].branch)),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        boxShadow: [BoxShadow(color: c.shadow.withValues(alpha: 0.10), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              item(0),
              item(1),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: _CreateButton(size: 46, raised: true)),
              item(2),
              item(3),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.active, required this.onTap});

  final _Tab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = active ? c.link : c.textMuted;
    return Pressable(
      onTap: onTap,
      semanticLabel: tab.label,
      builder: (context, _) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: AppDurations.medium,
            curve: Curves.easeOut,
            width: 48,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: active ? c.accentTint : Colors.transparent, borderRadius: AppRadius.all(15)),
            child: _TabIcon(tab: tab, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            tab.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.micro.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.tab, required this.color});

  final _Tab tab;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIcon(tab.icon, size: 22, color: color),
        if (tab.dot)
          PositionedDirectional(
            top: -2,
            end: -2,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: c.danger,
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
