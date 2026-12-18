import 'dart:async';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../../../app/shell/app_scaffold.dart';
import '../../../app/app_services.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_text.dart';
import '../../../core/network/live_client.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/api_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/toast.dart';
import '../../../l10n/l10n.dart';
import '../../tasks/data/task_models.dart';
import '../../tasks/presentation/task_detail.dart';
import '../../ports/data/ports_api.dart';
import '../application/chat_clipboard.dart';
import '../application/mentions.dart';
import '../data/message_models.dart';
import '../data/messages_api.dart';
import 'chat_composer.dart';
import 'chat_format.dart';
import 'chat_info.dart';
import 'message_tile.dart';

const _pollEvery = Duration(seconds: 12);
const _flashFor = Duration(milliseconds: 1200);
const _jumpSteps = 60;

class ChatPage extends StatelessWidget {
  const ChatPage({super.key, required this.thread, required this.api, required this.meId, required this.onLast, required this.onRead});

  final ChatThread thread;
  final MessagesApi api;
  final int meId;
  final ValueChanged<Message?> onLast;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: thread.port.name,
      actions: [AppIconButton(icon: AppIcons.users, label: context.l10n.commonMembers, onPressed: () => showPortInfo(context, thread.port, meId))],
      body: ChatPane(thread: thread, api: api, meId: meId, onLast: onLast, onRead: onRead, showHeader: false),
    );
  }
}

class ChatPane extends StatefulWidget {
  const ChatPane({super.key, required this.thread, required this.api, required this.meId, required this.onLast, required this.onRead, this.showHeader = true});

  final ChatThread thread;
  final MessagesApi api;
  final int meId;
  final ValueChanged<Message?> onLast;
  final VoidCallback onRead;
  final bool showHeader;

  @override
  State<ChatPane> createState() => _ChatPaneState();
}

class _ChatPaneState extends State<ChatPane> with WidgetsBindingObserver {
  late final AppServices _services = AppServicesScope.of(context);
  late final LiveClient _liveClient = _services.live;
  StreamSubscription<LiveEvent>? _live;
  final _ctl = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  List<Message> _messages = const [];
  List<MentionSource> _sources = const [];
  MentionQuery? _query;
  Message? _editing;
  Message? _replyingTo;
  int? _flashId;
  Timer? _flashTimer;
  final _keys = <int, GlobalKey>{};
  String? _attachment;
  Timer? _poll;
  Object? _error;
  int _page = 1;
  bool _hasOlder = false;
  bool _loading = true;
  bool _loadingOlder = false;
  bool _sending = false;
  bool _foreground = true;
  bool _visible = false;

  PortRef get _port => widget.thread.port;
  MessagesApi get _api => widget.api;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctl.addListener(_detect);
    _poll = Timer.periodic(_pollEvery, (_) {
      if (!_liveClient.connected.value) _refresh();
    });
    _live = _liveClient.of({'message', 'ready'}).listen((e) {
      if (e.type == 'ready' || e.port == _port.id) _refresh();
    });
    _loadFirst();
  }

  /// Boshqa bo'lim ochilganda chat daraxtda qoladi: ko'rinmayotganda yangilanmaydi va xabarlarni o'qilgan qilmaydi.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    visible ? _services.openChat = _port : _leaveChat();
    if (visible) _refresh();
  }

  void _leaveChat() {
    if (_services.openChat?.id == _port.id) _services.openChat = null;
  }

  @override
  void dispose() {
    _leaveChat();
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _flashTimer?.cancel();
    _live?.cancel();
    _ctl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) _refresh();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _api.page(_port.id, 1);
      if (!mounted) return;
      setState(() {
        _messages = page.items;
        _hasOlder = page.hasMore;
        _page = 1;
        _loading = false;
      });
      widget.onLast(_messages.firstOrNull);
      _markRead();
      _api.mentionSources(_port.id).then((s) {
        if (mounted) setState(() => _sources = s);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _refresh() async {
    if (_loading || _loadingOlder || _sending || !_foreground || !_visible || !mounted) return;
    try {
      final page = await _api.page(_port.id, 1);
      if (!mounted) return;
      final before = _messages.firstOrNull?.id;
      final oldest = page.items.isEmpty ? null : page.items.last.id;
      final older = oldest == null
          ? const <Message>[]
          : [
              for (final m in _messages)
                if (m.id < oldest) m,
            ];
      setState(() {
        _messages = [...page.items, ...older];
        if (older.isEmpty) _hasOlder = page.hasMore;
      });
      widget.onLast(_messages.firstOrNull);
      if (_messages.firstOrNull?.id != before) _markRead();
    } catch (_) {
      return;
    }
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder) return;
    setState(() => _loadingOlder = true);
    try {
      final page = await _api.page(_port.id, _page + 1);
      if (!mounted) return;
      final known = {for (final m in _messages) m.id};
      setState(() {
        _messages = [..._messages, ...page.items.where((m) => !known.contains(m.id))];
        _page += 1;
        _hasOlder = page.hasMore;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _hasOlder = false);
      if (e.status != 404) showToast(context, errorText(context.l10n, e), tone: ToastTone.error);
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  Future<void> _markRead() async {
    try {
      _services.setUnreadMessages(await _api.markRead(_port.id));
      if (mounted) widget.onRead();
    } catch (_) {
      return;
    }
  }

  void _detect() {
    final sel = _ctl.selection;
    final next = sel.isValid && sel.isCollapsed ? typingAt(_ctl.text, sel.baseOffset) : null;
    final prev = _query;
    if (prev?.trigger == next?.trigger && prev?.query == next?.query && prev?.start == next?.start) return;
    setState(() => _query = next);
  }

  List<MentionOption> get _suggestions {
    final q = _query;
    if (q == null) return const [];
    final pool = q.trigger == '@'
        ? [
            for (final m in _port.team)
              if (m.user.id != widget.meId)
                MentionOption(
                  insert: '@${m.user.username}',
                  label: m.user.name,
                  hint: '@${m.user.username}',
                  search: '${m.user.username} ${m.user.name}'.toLowerCase(),
                  person: m.user,
                ),
          ]
        : [
            for (final s in _sources)
              MentionOption(
                insert: '#${s.key}',
                label: s.label,
                hint: '#${s.key}',
                search: '${s.key} ${s.label}'.toLowerCase(),
                isTask: s.isTask,
                kind: s.kind,
              ),
          ];
    return filterOptions(pool, q.query);
  }

  void _pick(MentionOption option) {
    final q = _query;
    if (q == null) return;
    final next = applyMention(_ctl.text, q, option.insert);
    _ctl.value = TextEditingValue(
      text: next.text,
      selection: TextSelection.collapsed(offset: next.caret),
    );
    _focus.requestFocus();
  }

  Future<void> _attach() async {
    final l10n = context.l10n;
    final choice = await showAppModal<String>(
      context,
      size: ModalSize.sm,
      builder: (ctx) => AppModal(
        title: l10n.chatAttach,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectTile(title: l10n.chatAttachImage, icon: AppIcons.image, onTap: () => Navigator.pop(ctx, 'image')),
            const SizedBox(height: 8),
            SelectTile(title: l10n.chatAttachFile, icon: AppIcons.file, onTap: () => Navigator.pop(ctx, 'file')),
            const SizedBox(height: 8),
            SelectTile(title: l10n.chatPaste, icon: AppIcons.copy, onTap: () => Navigator.pop(ctx, 'paste')),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'image':
        await _attachImage();
      case 'file':
        final file = await openFile();
        if (file != null) await _uploadFiles([file.path]);
      case 'paste':
        await _paste();
    }
  }

  void _insert(String text) {
    final value = _ctl.value;
    final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: value.text.length);
    _ctl.value = value.replaced(selection, text).copyWith(selection: TextSelection.collapsed(offset: selection.start + text.length));
    _focus.requestFocus();
  }

  Future<void> _uploadFiles(List<String> paths) async {
    if (!mounted) return;
    final api = PortsApi(AppServicesScope.of(context).api);
    setState(() => _sending = true);
    final keys = <String>[];
    final ok = await runAction(context, () async {
      for (final path in paths) {
        keys.add('#${(await api.upload(_port.id, path)).key}');
      }
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) _insert('${keys.join(' ')} ');
  }

  Future<void> _paste() async {
    final content = await readClipboard();
    if (!mounted) return;
    if (content.isEmpty) {
      final text = await Clipboard.getData(Clipboard.kTextPlain);
      if (mounted && text?.text != null) _insert(text!.text!);
      return;
    }
    if (content.imagePath != null && _editing == null) setState(() => _attachment = content.imagePath);
    if (content.files.isNotEmpty && _editing == null) await _uploadFiles(content.files);
    _focus.requestFocus();
  }

  Future<void> _copyText(Message m) async {
    await Clipboard.setData(ClipboardData(text: m.content));
    if (mounted) showToast(context, context.l10n.chatCopied, tone: ToastTone.success);
  }

  Future<void> _copyImage(Message m) async {
    final l10n = context.l10n;
    final ok = await copyImage(AppServicesScope.of(context).api, m.imageUrl!);
    if (mounted) showToast(context, ok ? l10n.chatCopied : l10n.chatCopyFailed, tone: ok ? ToastTone.success : ToastTone.error);
  }

  Future<void> _copyFile(MentionedDocument document) async {
    final l10n = context.l10n;
    final ok = await copyDocument(AppServicesScope.of(context).api, document);
    if (!ok) await Clipboard.setData(ClipboardData(text: '#${document.key}'));
    if (mounted) showToast(context, ok ? l10n.chatCopied : l10n.portKeyCopied('#${document.key}'), tone: ToastTone.success);
  }

  Future<void> _attachImage() async {
    final l10n = context.l10n;
    final file = await openFile(acceptedTypeGroups: [imageTypeGroup(l10n.chatImages)]);
    if (file == null || !mounted) return;
    setState(() => _attachment = file.path);
    _focus.requestFocus();
  }

  void _cancelEdit() {
    setState(() => _editing = null);
    _ctl.clear();
  }

  void _startEdit(Message m) {
    setState(() {
      _editing = m;
      _replyingTo = null;
      _attachment = null;
    });
    _ctl.value = TextEditingValue(
      text: m.content,
      selection: TextSelection.collapsed(offset: m.content.length),
    );
    _focus.requestFocus();
  }

  void _startReply(Message m) {
    if (_editing != null) _cancelEdit();
    setState(() => _replyingTo = m);
    _focus.requestFocus();
  }

  void _cancelReply() => setState(() => _replyingTo = null);

  void _flash(int id) {
    _flashTimer?.cancel();
    setState(() => _flashId = id);
    _flashTimer = Timer(_flashFor, () {
      if (mounted) setState(() => _flashId = null);
    });
  }

  /// Javob berilgan xabarga o'tadi: ko'rinmasa ro'yxatni suradi, yuklanmagan bo'lsa eskilarini yuklaydi.
  Future<void> _jumpTo(int id) async {
    for (var step = 0; step < _jumpSteps && mounted; step++) {
      final target = _keys[id]?.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(target, alignment: 0.5, duration: AppDurations.medium);
        if (mounted) _flash(id);
        return;
      }
      final loaded = _messages.any((m) => m.id == id);
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      if (!loaded || position.pixels >= position.maxScrollExtent) {
        if (!_hasOlder) return;
        await _loadOlder();
      } else {
        _scroll.jumpTo(math.min(position.pixels + position.viewportDimension * 0.8, position.maxScrollExtent));
      }
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    final content = _ctl.text.trim();
    final editing = _editing;
    if (editing != null) {
      if (content.isEmpty && editing.imageUrl == null) return;
      if (content == editing.content) {
        _cancelEdit();
        return;
      }
      setState(() => _sending = true);
      Message? saved;
      final ok = await runAction(context, () async => saved = await _api.edit(editing.id, content));
      if (!mounted) return;
      setState(() => _sending = false);
      if (ok && saved != null) {
        setState(() => _messages = [for (final m in _messages) m.id == saved!.id ? saved! : m]);
        widget.onLast(_messages.firstOrNull);
        _cancelEdit();
      }
      return;
    }
    final path = _attachment;
    final reply = _replyingTo;
    if (content.isEmpty && path == null) return;
    setState(() => _sending = true);
    Message? created;
    final ok = await runAction(context, () async => created = await _api.send(_port.id, content, imagePath: path, replyTo: reply?.id));
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok && created != null) {
      _ctl.clear();
      setState(() {
        _attachment = null;
        if (_replyingTo?.id == reply?.id) _replyingTo = null;
        if (!_messages.any((m) => m.id == created!.id)) _messages = [created!, ..._messages];
      });
      widget.onLast(created);
      if (_scroll.hasClients) _scroll.animateTo(0, duration: AppDurations.medium, curve: Curves.easeOut);
    }
  }

  Future<void> _actions(Message m) async {
    final l10n = context.l10n;
    final open = !_port.closed;
    if (m.isDeleted) return;
    final mine = m.isMine(widget.meId) && open;
    final canDelete = m.canDelete(widget.meId) && open;
    final items = <(String, AppIcons, String)>[
      if (open) ('reply', AppIcons.reply, l10n.chatReply),
      if (m.content.isNotEmpty) ('text', AppIcons.copy, l10n.chatCopyText),
      if (m.imageUrl != null) ('image', AppIcons.image, l10n.chatCopyImage),
      for (final d in m.documents) ('doc:${d.id}', AppIcons.file, l10n.chatCopyFile(d.name)),
      if (mine) ('edit', AppIcons.edit, l10n.edit),
      if (canDelete) ('delete', AppIcons.trash, l10n.delete),
    ];
    if (items.isEmpty) return;
    final choice = await showAppModal<String>(
      context,
      size: ModalSize.sm,
      builder: (ctx) => AppModal(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (value, icon, title)) in items.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              SelectTile(title: title, icon: icon, onTap: () => Navigator.pop(ctx, value)),
            ],
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'reply') _startReply(m);
    if (choice == 'edit') _startEdit(m);
    if (choice == 'delete') await _delete(m);
    if (choice == 'text') await _copyText(m);
    if (choice == 'image') await _copyImage(m);
    for (final d in m.documents) {
      if (choice == 'doc:${d.id}') await _copyFile(d);
    }
  }

  Future<void> _delete(Message m) async {
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.chatDeleteTitle,
      message: l10n.chatDeleteMessage,
      confirmText: l10n.delete,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await runAction(context, () => _api.delete(m.id));
    if (!done || !mounted) return;
    setState(() {
      _messages = [
        for (final x in _messages)
          if (x.id == m.id)
            x.deleted()
          else if (x.reply?.id == m.id)
            x.withReplyDeleted()
          else
            x,
      ];
      if (_replyingTo?.id == m.id) _replyingTo = null;
    });
    if (_editing?.id == m.id) _cancelEdit();
    widget.onLast(_messages.firstOrNull);
  }

  Future<void> _openTask(MentionedTask mention) async {
    final l10n = context.l10n;
    try {
      final task = await _api.task(mention.id);
      if (!mounted) return;
      await showTaskDetail(context, api: _api.tasks, task: task, port: _port, meId: widget.meId, onChanged: (_) {}, onDeleted: () {});
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.status == 404 ? l10n.chatTaskNoAccess : errorText(l10n, e), tone: ToastTone.error);
    }
  }

  MessageHandlers get _handlers => MessageHandlers(
    onTask: _openTask,
    onDoc: (d) => showDocumentInfo(context, d, _port),
    onActions: _actions,
    onReply: _port.closed ? null : _startReply,
    onDelete: _port.closed ? null : _delete,
    onQuote: _jumpTo,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader) _header(context),
        Expanded(child: _body(context)),
        if (_port.closed)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.borderSoft)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  AppIcon(AppIcons.lock, size: 16, color: c.textMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.chatClosedNote, style: AppText.caption.copyWith(color: c.textSecondary)),
                  ),
                ],
              ),
            ),
          )
        else
          ChatComposer(
            controller: _ctl,
            focus: _focus,
            suggestions: _suggestions,
            onPick: _pick,
            onSend: _send,
            onAttach: _attach,
            onPaste: _paste,
            onChanged: (_) {},
            sending: _sending,
            editing: _editing != null,
            onCancelEdit: _cancelEdit,
            reply: _replyingTo == null ? null : (name: quoteName(context, MessageReply.of(_replyingTo!), widget.meId), text: quoteText(context, MessageReply.of(_replyingTo!))),
            onCancelReply: _cancelReply,
            attachmentPath: _attachment,
            onRemoveAttachment: () => setState(() => _attachment = null),
          ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Pressable(
      onTap: () => showPortInfo(context, _port, widget.meId),
      semanticLabel: _port.name,
      builder: (context, s) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: s.active ? c.surface2 : c.surface,
          border: Border(bottom: BorderSide(color: c.borderSoft)),
        ),
        child: Row(
          children: [
            UserAvatar(name: _port.name, size: 42, square: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _port.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.title.copyWith(color: c.textStrong),
                  ),
                  Text(l10n.commonMembersCount(_port.team.length), style: AppText.small.copyWith(color: c.textMuted)),
                ],
              ),
            ),
            AppIcon(AppIcons.chevronRight, size: 16, color: c.textFaint),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    if (_loading) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent));
    if (_error != null && _messages.isEmpty) {
      return Center(
        child: ErrorState(error: _error, onRetry: _loadFirst),
      );
    }
    if (_messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _port.closed ? l10n.chatNoMessages : l10n.chatSayHello,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: c.textMuted),
          ),
        ),
      );
    }
    final handlers = _handlers;
    final list = ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      itemCount: _messages.length + (_hasOlder ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == _messages.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: AppButton(label: l10n.chatLoadOlder, loading: _loadingOlder, onPressed: _loadOlder),
            ),
          );
        }
        final m = _messages[i];
        final older = i + 1 < _messages.length ? _messages[i + 1] : null;
        final newDay = older == null || !sameDay(older.createdAt, m.createdAt);
        final first = newDay || older.isEvent || older.user?.id != m.user?.id;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (newDay)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Center(child: StatusBadge(label: dayLabel(context, m.createdAt))),
              ),
            if (m.isEvent)
              EventLine(message: m, meId: widget.meId, handlers: handlers)
            else
              MessageBubble(
                key: _keys.putIfAbsent(m.id, GlobalKey.new),
                message: m,
                meId: widget.meId,
                first: first,
                handlers: handlers,
                flash: _flashId == m.id,
              ),
          ],
        );
      },
    );
    if (!context.hasPrecisePointer) return list;
    return SelectionArea(contextMenuBuilder: (_, _) => const SizedBox.shrink(), child: list);
  }
}
