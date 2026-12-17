import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_services.dart';
import '../../../core/network/live_client.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../app/shell/toolbar_scope.dart';
import '../../../core/format/dates.dart';
import '../../../core/config/app_config.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/error_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/board.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../application/notification_routes.dart';
import '../data/notification_models.dart';
import '../data/notifications_api.dart';
import 'notification_tile.dart';
import '../../../core/layout/page_width.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.pollInterval = const Duration(seconds: 30)});

  final Duration pollInterval;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _pageSize = 30;

  late final AppServices _services = AppServicesScope.of(context);
  late final NotificationsApi _api = NotificationsApi(_services.api);
  Timer? _timer;
  StreamSubscription<LiveEvent>? _live;
  bool _unreadOnly = false;
  List<AppNotification> _items = const [];
  bool _hasMore = false;
  bool _loading = true;
  bool _marking = false;
  Object? _error;
  bool _visible = true;

  int get _unread => _services.unreadNotifications.value;

  set _unread(int value) => _services.unreadNotifications.value = value;

  @override
  void initState() {
    super.initState();
    _services.unreadNotifications.addListener(_onUnread);
    _load();
    _timer = Timer.periodic(widget.pollInterval, (_) {
      if (!_services.live.connected.value) _poll();
    });
    _live = _services.live.of({'notification', 'ready'}).listen((_) => _poll());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    final shown = visible && !_visible;
    _visible = visible;
    if (shown) _poll();
  }

  void _onUnread() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _live?.cancel();
    _services.unreadNotifications.removeListener(_onUnread);
    super.dispose();
  }

  Future<int> _count() async {
    try {
      return await _api.unreadCount();
    } catch (_) {
      return _unread;
    }
  }

  bool get _hasUnread => _unread > 0 || _items.any((n) => !n.isRead);

  Future<void> _load({bool keep = false}) async {
    final unreadOnly = _unreadOnly;
    setState(() {
      _loading = true;
      _error = null;
      if (!keep) _items = const [];
    });
    try {
      final count = _count();
      final page = await _api.page(unreadOnly: unreadOnly, size: _pageSize);
      final unread = await count;
      if (!mounted || unreadOnly != _unreadOnly) return;
      setState(() {
        _items = page.items;
        _hasMore = page.hasMore;
        _unread = unread;
      });
    } catch (e) {
      if (mounted && unreadOnly == _unreadOnly) {
        setState(() => _error = e);
        if (keep && _items.isNotEmpty) showToast(context, errorText(context.l10n, e), tone: ToastTone.error);
      }
    } finally {
      if (mounted && unreadOnly == _unreadOnly) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loading || _items.isEmpty) return;
    final unreadOnly = _unreadOnly;
    setState(() => _loading = true);
    try {
      final page = await _api.page(unreadOnly: unreadOnly, before: _items.last.id, size: _pageSize);
      if (!mounted || unreadOnly != _unreadOnly) return;
      setState(() {
        _items = [..._items, ...page.items];
        _hasMore = page.hasMore;
      });
    } catch (e) {
      if (mounted) showToast(context, errorText(context.l10n, e), tone: ToastTone.error);
    } finally {
      if (mounted && unreadOnly == _unreadOnly) setState(() => _loading = false);
    }
  }

  Future<void> _poll() async {
    if (_loading || !mounted || !_visible) return;
    final unreadOnly = _unreadOnly;
    try {
      final count = _count();
      final page = await _api.page(unreadOnly: unreadOnly, size: _pageSize);
      final unread = await count;
      if (!mounted || _loading || unreadOnly != _unreadOnly) return;
      final fresh = {for (final n in page.items) n.id: n};
      final known = {for (final n in _items) n.id};
      setState(() {
        _unread = unread;
        _items = [
          for (final n in page.items)
            if (!known.contains(n.id)) n,
          for (final n in _items) fresh[n.id] ?? n,
        ];
      });
    } catch (_) {
      return;
    }
  }

  void _replace(AppNotification note) => _items = [for (final n in _items) n.id == note.id ? note : n];

  Future<void> _markRead(AppNotification note) async {
    if (note.isRead) return;
    setState(() {
      _replace(note.withRead(true));
      _unread = math.max(0, _unread - 1);
    });
    final ok = await runAction(context, () => _api.markRead(note.id));
    if (!ok && mounted) {
      setState(() {
        _replace(note);
        _unread++;
      });
    }
  }

  Future<void> _open(AppNotification note) async {
    final route = routeForNotificationUrl(note.url);
    unawaited(_markRead(note));
    if (route == null) {
      await _openOnSite(note.url);
      return;
    }
    if (isShellTabRoute(route)) {
      context.go(route);
    } else {
      await context.push(route);
    }
  }

  Future<void> _openOnSite(String url) async {
    final link = url.trim();
    if (link.isEmpty || link == '/') return;
    final uri = Uri.tryParse(link.startsWith('http') ? link : '${AppConfig.siteUrl}$link');
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _readAll() async {
    if (_marking) return;
    final before = _items;
    final count = _unread;
    setState(() {
      _marking = true;
      _items = [for (final n in _items) n.withRead(true)];
      _unread = 0;
    });
    final ok = await runAction(context, _api.markAllRead);
    if (!mounted) return;
    setState(() {
      _marking = false;
      if (!ok) {
        _items = before;
        _unread = count;
      }
    });
  }

  void _switch(bool unreadOnly) {
    if (unreadOnly == _unreadOnly) return;
    _unreadOnly = unreadOnly;
    _load();
  }

  List<Object> _entries() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final l10n = context.l10n;
    final entries = <Object>[];
    String? last;
    for (final n in _items) {
      final local = n.createdAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final label = day == today
          ? l10n.dateToday
          : day == DateTime(today.year, today.month, today.day - 1)
          ? l10n.commonYesterday
          : context.formatDate(day);
      if (label != last) {
        entries.add(label);
        last = label;
      }
      entries.add(n);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      title: l10n.navNotifications,
      body: PageWidth(
        maxWidth: kNarrowPageMaxWidth,
        builder: (context, inset) => Column(
          children: [
            ToolbarScope(
              padding: inset + const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SegmentedControl<bool>(
                    value: _unreadOnly,
                    onChanged: _switch,
                    options: [
                      ChoiceOption(value: false, label: l10n.commonAll2, icon: AppIcons.bell),
                      ChoiceOption(value: true, label: l10n.notifUnread, icon: AppIcons.circleDot, count: _unread > 0 ? _unread : null),
                    ],
                  ),
                  const Spacer(),
                  if (context.boardWide)
                    AppButton(label: l10n.notifMarkAllRead, icon: AppIcons.check, size: AppButtonSize.sm, onPressed: _hasUnread && !_marking ? _readAll : null)
                  else
                    AppIconButton(icon: AppIcons.check, label: l10n.notifMarkAllRead, onPressed: _hasUnread && !_marking ? _readAll : null),
                ],
              ),
            ),
            Expanded(child: _content(l10n, inset)),
          ],
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l10n, EdgeInsets inset) {
    if (_items.isEmpty) {
      if (_loading) {
        return Center(
          child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4, color: context.colors.accent)),
        );
      }
      if (_error != null) {
        return Center(
          child: SingleChildScrollView(
            child: ErrorState(error: _error, onRetry: _load),
          ),
        );
      }
      return RefreshIndicator(
        color: context.colors.accent,
        onRefresh: () => _load(keep: true),
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: box.maxHeight,
              child: Center(
                child: _unreadOnly
                    ? EmptyState(icon: AppIcons.checkCircle, title: l10n.notifCaughtUp, hint: l10n.notifCaughtUpHint)
                    : EmptyState(icon: AppIcons.bell, title: l10n.notifEmpty, hint: l10n.notifEmptyHint),
              ),
            ),
          ),
        ),
      );
    }
    final entries = _entries();
    return RefreshIndicator(
      color: context.colors.accent,
      onRefresh: () => _load(keep: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: inset + const EdgeInsets.fromLTRB(12, 4, 12, 24),
        itemCount: entries.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == entries.length) {
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: AppButton(label: l10n.notifShowOlder, loading: _loading, onPressed: _loadMore),
              ),
            );
          }
          final entry = entries[i];
          if (entry is String) {
            return Padding(padding: const EdgeInsets.fromLTRB(6, 14, 6, 6), child: SectionLabel(entry));
          }
          final note = entry as AppNotification;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: NotificationTile(notification: note, onTap: () => _open(note)),
          );
        },
      ),
    );
  }
}
