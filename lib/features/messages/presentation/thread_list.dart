import 'package:flutter/material.dart';

import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../data/message_models.dart';

List<ChatThread> sortThreads(List<ChatThread> threads) {
  final sorted = [...threads];
  sorted.sort((a, b) {
    final closed = (a.port.closed ? 1 : 0) - (b.port.closed ? 1 : 0);
    if (closed != 0) return closed;
    final at = a.last?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bt = b.last?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bt.compareTo(at);
  });
  return sorted;
}

List<ChatThread> filterThreads(List<ChatThread> threads, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return threads;
  return [
    for (final t in threads)
      if (t.port.name.toLowerCase().contains(q) ||
          t.port.team.any((m) => m.user.name.toLowerCase().contains(q) || m.user.username.toLowerCase().contains(q)) ||
          (t.last?.content.toLowerCase().contains(q) ?? false))
        t,
  ];
}

class ThreadList extends StatelessWidget {
  const ThreadList({
    super.key,
    required this.threads,
    required this.unread,
    required this.activeId,
    required this.meId,
    required this.query,
    required this.onQuery,
    required this.onOpen,
  });

  final List<ChatThread> threads;
  final Map<int, int> unread;
  final int? activeId;
  final int meId;
  final TextEditingController query;
  final ValueChanged<String> onQuery;
  final ValueChanged<ChatThread> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final filtered = filterThreads(sortThreads(threads), query.text);
    final open = [
      for (final t in filtered)
        if (!t.port.closed) t,
    ];
    final closed = [
      for (final t in filtered)
        if (t.port.closed) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: AppTextField(controller: query, icon: AppIcons.search, hint: l10n.chatSearchHint, onChanged: onQuery),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      threads.isEmpty ? l10n.chatNoConversations : l10n.chatNoMatches(query.text.trim()),
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: c.textMuted),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final t in open) _tile(context, t),
                    if (closed.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 6), child: SectionLabel(l10n.chatCompleted)),
                    for (final t in closed) _tile(context, t),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, ChatThread t) =>
      ThreadTile(thread: t, unread: unread[t.id] ?? 0, active: t.id == activeId, meId: meId, onTap: () => onOpen(t));
}

String lastLine(BuildContext context, ChatThread thread, int meId) {
  final l10n = context.l10n;
  final last = thread.last;
  if (last == null) return l10n.chatNoMessagesYet;
  final who = last.isMine(meId) ? l10n.commonYou : (last.user?.name ?? l10n.chatDeletedUser);
  if (last.isEvent) return '$who ${last.content}';
  if (last.isDeleted) return '$who: ${l10n.chatMessageDeleted}';
  return '$who: ${last.content.isNotEmpty ? last.content : l10n.chatPhoto}';
}

class ThreadTile extends StatelessWidget {
  const ThreadTile({super.key, required this.thread, required this.unread, required this.active, required this.meId, required this.onTap});

  final ChatThread thread;
  final int unread;
  final bool active;
  final int meId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final last = thread.last;
    return Pressable(
      onTap: onTap,
      selected: active,
      semanticLabel: thread.port.name,
      builder: (context, s) => Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: active ? c.accentTint : (s.active ? c.surface2 : Colors.transparent),
        child: Row(
          children: [
            Opacity(
              opacity: thread.port.closed ? 0.6 : 1,
              child: UserAvatar(name: thread.port.name, size: 44, square: true),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.port.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyLg.copyWith(fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w600, color: c.text),
                        ),
                      ),
                      if (last != null) ...[const SizedBox(width: 8), Text(context.timeAgo(last.createdAt), style: AppText.small.copyWith(color: c.textFaint))],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lastLine(context, thread, meId),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(
                            color: unread > 0 ? c.textBody : c.textMuted,
                            fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (unread > 0) ...[
                        const SizedBox(width: 8),
                        Semantics(label: l10n.chatUnread(unread), child: CountBadge(unread > 99 ? '99+' : '$unread', accent: true)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
