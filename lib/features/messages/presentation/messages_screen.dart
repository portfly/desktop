import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../core/network/live_client.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/l10n.dart';
import '../data/message_models.dart';
import '../data/messages_api.dart';
import 'chat_pane.dart';
import 'thread_list.dart';

const _wideBreakpoint = kMinWindowWidth;
const _listRefresh = Duration(seconds: 30);

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, this.portUid});

  final String? portUid;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final MessagesApi _api = MessagesApi(AppServicesScope.of(context).api);
  late final LiveClient _liveClient = AppServicesScope.of(context).live;
  StreamSubscription<LiveEvent>? _live;
  final _query = TextEditingController();
  List<ChatThread> _threads = const [];
  Map<int, int> _unread = const {};
  int? _activeId;
  bool _loading = true;
  Object? _error;
  bool _deepLinked = false;
  Timer? _refresher;

  int get _me => AppServicesScope.of(context).auth.account?.id ?? 0;

  @override
  void initState() {
    super.initState();
    _refresher = Timer.periodic(_listRefresh, (_) {
      if (!_liveClient.connected.value) _refreshQuiet();
    });
    _live = _liveClient.of({'message', 'read', 'ready'}).listen((_) => _refreshQuiet());
    _load();
  }

  @override
  void didUpdateWidget(MessagesScreen old) {
    super.didUpdateWidget(old);
    if (old.portUid != widget.portUid) {
      _deepLinked = false;
      _selectWanted();
    }
  }

  @override
  void dispose() {
    _refresher?.cancel();
    _live?.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([_api.threads(), _api.unread()]);
      if (!mounted) return;
      setState(() {
        _threads = results[0] as List<ChatThread>;
        _unread = results[1] as Map<int, int>;
        _loading = false;
      });
      _selectWanted(initial: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _refreshQuiet() async {
    if (_loading || !mounted) return;
    try {
      final results = await Future.wait([_api.recent(), _api.unread()]);
      if (!mounted) return;
      final last = results[0] as Map<int, Message>;
      setState(() {
        _threads = [for (final t in _threads) last.containsKey(t.id) && (t.last == null || last[t.id]!.id >= t.last!.id) ? t.withLast(last[t.id]) : t];
        _unread = results[1] as Map<int, int>;
      });
    } catch (_) {
      return;
    }
  }

  ChatThread? _wanted() {
    final wanted = widget.portUid;
    if (wanted == null || wanted.isEmpty) return null;
    for (final t in _threads) {
      if (t.port.uid == wanted || '${t.id}' == wanted) return t;
    }
    return null;
  }

  bool get _wide => MediaQuery.sizeOf(context).width >= _wideBreakpoint;

  void _selectWanted({bool initial = false}) {
    final wanted = _wanted();
    if (_wide) {
      final pick = wanted ?? (initial && _activeId == null ? (_threads.isEmpty ? null : sortThreads(_threads).first) : null);
      if (pick != null && pick.id != _activeId) setState(() => _activeId = pick.id);
      return;
    }
    if (wanted != null && !_deepLinked) {
      _deepLinked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openPage(wanted);
      });
    }
  }

  void _setLast(int portId, Message? last) {
    final i = _threads.indexWhere((t) => t.id == portId);
    if (i < 0) return;
    setState(() => _threads = [..._threads]..[i] = _threads[i].withLast(last));
  }

  void _markRead(int portId) {
    if ((_unread[portId] ?? 0) == 0) return;
    setState(() => _unread = {..._unread}..remove(portId));
  }

  Future<void> _openPage(ChatThread thread) async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatPage(thread: thread, api: _api, meId: _me, onLast: (m) => _setLast(thread.id, m), onRead: () => _markRead(thread.id)),
      ),
    );
    if (mounted) _refreshQuiet();
  }

  void _open(ChatThread thread) {
    if (_wide) {
      setState(() => _activeId = thread.id);
    } else {
      _openPage(thread);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(title: context.l10n.navMessages, body: _body(context));
  }

  Widget _body(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    if (_loading) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent));
    if (_error != null) {
      return Center(
        child: ErrorState(error: _error, onRetry: _load),
      );
    }
    if (_threads.isEmpty) {
      return Center(
        child: EmptyState(icon: AppIcons.message, title: l10n.chatNoConversationsTitle, hint: l10n.chatNoConversationsHint),
      );
    }

    final list = ThreadList(
      threads: _threads,
      unread: _unread,
      activeId: _wide ? _activeId : null,
      meId: _me,
      query: _query,
      onQuery: (_) => setState(() {}),
      onOpen: _open,
    );
    if (!_wide) return list;

    ChatThread? active;
    for (final t in _threads) {
      if (t.id == _activeId) active = t;
    }
    return Row(
      children: [
        SizedBox(
          width: 340,
          child: ColoredBox(color: c.surface, child: list),
        ),
        VerticalDivider(width: 1, color: c.borderSoft),
        Expanded(
          child: active == null
              ? Center(
                  child: EmptyState(icon: AppIcons.message, title: l10n.chatPickTitle, hint: l10n.chatPickHint),
                )
              : ChatPane(
                  key: ValueKey(active.id),
                  thread: active,
                  api: _api,
                  meId: _me,
                  onLast: (m) => _setLast(active!.id, m),
                  onRead: () => _markRead(active!.id),
                ),
        ),
      ],
    );
  }
}
