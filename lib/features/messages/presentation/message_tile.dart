import 'package:flutter/material.dart';

import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../../tasks/data/task_models.dart';
import '../application/mentions.dart';
import '../data/message_models.dart';
import 'chat_format.dart';
import 'chat_image.dart';
import 'mention_text.dart';

class MessageHandlers {
  const MessageHandlers({
    this.onUser,
    required this.onTask,
    required this.onDoc,
    required this.onActions,
    this.onReply,
    this.onDelete,
    this.onQuote,
  });

  final ValueChanged<Person>? onUser;
  final ValueChanged<MentionedTask> onTask;
  final ValueChanged<MentionedDocument> onDoc;
  final ValueChanged<Message>? onActions;
  final ValueChanged<Message>? onReply;
  final ValueChanged<Message>? onDelete;
  final ValueChanged<int>? onQuote;
}

String quoteName(BuildContext context, MessageReply reply, int meId) {
  final l10n = context.l10n;
  return reply.isMine(meId) ? l10n.commonYou : (reply.user?.name ?? l10n.chatDeletedUser);
}

String quoteText(BuildContext context, MessageReply reply) => reply.content.isNotEmpty ? reply.content : (reply.hasImage ? context.l10n.chatPhoto : '');

AppIcons documentIcon(String kind) => switch (kind) {
  'sheet' => AppIcons.fileSheet,
  'pdf' => AppIcons.file,
  'image' => AppIcons.image,
  _ => AppIcons.fileText,
};

class EventLine extends StatelessWidget {
  const EventLine({super.key, required this.message, required this.meId, required this.handlers});

  final Message message;
  final int meId;
  final MessageHandlers handlers;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final who = message.isMine(meId) ? l10n.commonYou : (message.user?.name ?? l10n.chatDeletedUser);
    final style = AppText.small.copyWith(color: c.textMuted, height: 1.5);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  who,
                  style: style.copyWith(fontWeight: FontWeight.w600, color: c.textSecondary),
                ),
                MentionText(parts: splitMessage(message), style: style, onUser: handlers.onUser, onTask: handlers.onTask, onDoc: handlers.onDoc),
                Text('· ${context.formatTime(message.createdAt)}', style: style.copyWith(color: c.textFaint)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _actionSize = 44.0;
const _actionChrome = 8.0;
const _actionPill = 36.0;
const _actionDot = 30.0;

class MessageBubble extends StatefulWidget {
  const MessageBubble({super.key, required this.message, required this.meId, required this.first, required this.handlers, this.flash = false});

  final Message message;
  final int meId;
  final bool first;
  final MessageHandlers handlers;
  final bool flash;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _hover = false;

  Message get message => widget.message;
  int get meId => widget.meId;
  bool get first => widget.first;
  MessageHandlers get handlers => widget.handlers;

  void _setHover(bool value) {
    if (_hover != value) setState(() => _hover = value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final mine = message.isMine(meId);
    final sender = message.user?.name ?? l10n.chatDeletedUser;
    final maxWidth = (MediaQuery.sizeOf(context).width * 0.78).clamp(240.0, 520.0);
    final deleted = message.isDeleted;
    final text = deleted || message.content.isEmpty ? null : message.content;
    final compact = text == null && !deleted;

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 12, vertical: compact ? 4 : 8),
      decoration: BoxDecoration(
        color: mine ? c.accentTint : c.surface2,
        border: widget.flash ? Border.all(color: c.accent, width: 2) : null,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(first && !mine ? 4 : 16),
          topEnd: Radius.circular(first && mine ? 4 : 16),
          bottomStart: const Radius.circular(16),
          bottomEnd: const Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!deleted && message.reply != null)
            _Quote(reply: message.reply!, meId: meId, compact: compact, onTap: handlers.onQuote == null ? null : () => handlers.onQuote!(message.reply!.id))
          else if (!deleted && message.replyDeleted)
            _DeletedQuote(compact: compact),
          if (deleted)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(AppIcons.trash, size: 14, color: c.textMuted),
                const SizedBox(width: 6),
                Text(l10n.chatMessageDeleted, style: AppText.body.copyWith(color: c.textMuted, fontStyle: FontStyle.italic)),
              ],
            ),
          if (!deleted && message.imageUrl != null) ...[
            ChatImage(
              path: message.imageUrl!,
              title: mine ? l10n.chatPhotoFromYou : l10n.chatPhotoFrom(sender),
              width: message.imageWidth,
              height: message.imageHeight,
            ),
            if (text != null) const SizedBox(height: 6),
          ],
          if (text != null)
            MentionText(
              parts: splitMessage(message, compact: true),
              style: AppText.bodyLg.copyWith(color: c.text, height: 1.4),
              onUser: handlers.onUser,
              onTask: handlers.onTask,
              onDoc: handlers.onDoc,
            ),
          for (final d in message.documents) ...[const SizedBox(height: 6), _FileCard(doc: d, onTap: () => handlers.onDoc(d))],
          Padding(
            padding: EdgeInsets.only(top: 4, left: compact ? 8 : 0, right: compact ? 8 : 0, bottom: compact ? 4 : 0),
            child: Text(
              message.edited && !deleted ? '${context.formatTime(message.createdAt)} · ${l10n.chatEdited}' : context.formatTime(message.createdAt),
              style: AppText.micro.copyWith(color: c.textFaint, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );

    final actionable = handlers.onActions != null;
    final tappable = actionable
        ? GestureDetector(onLongPress: () => handlers.onActions!(message), onSecondaryTap: () => handlers.onActions!(message), child: bubble)
        : bubble;
    final hoverActions = context.hasPrecisePointer && !deleted && (handlers.onReply != null || handlers.onDelete != null);
    final content = hoverActions
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mine) _actions(),
              Flexible(child: tappable),
              if (!mine) _actions(),
            ],
          )
        : tappable;

    final row = Padding(
      padding: EdgeInsets.only(top: first ? 10 : 2, left: 12, right: 12),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!mine)
            SizedBox(
              width: 44,
              child: first
                  ? Pressable(
                      onTap: message.user == null || handlers.onUser == null ? null : () => handlers.onUser!(message.user!),
                      semanticLabel: sender,
                      builder: (context, _) => SizedBox(
                        width: 44,
                        height: 44,
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: UserAvatar(name: sender, photo: message.user?.photo, size: 34),
                        ),
                      ),
                    )
                  : null,
            ),
          Flexible(
            child: Column(
              crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (first && !mine)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4, bottom: 3),
                    child: Text(
                      sender,
                      style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.textMuted),
                    ),
                  ),
                content,
              ],
            ),
          ),
        ],
      ),
    );
    if (!hoverActions) return row;
    return MouseRegion(onEnter: (_) => _setHover(true), onExit: (_) => _setHover(false), child: row);
  }

  Widget _actions() {
    final c = context.colors;
    final l10n = context.l10n;
    final reply = handlers.onReply != null;
    final delete = handlers.onDelete != null && message.canDelete(meId);
    final count = (reply ? 1 : 0) + (delete ? 1 : 0);
    if (count == 0) return const SizedBox.shrink();
    final width = count * _actionSize + _actionChrome;
    if (!_hover) return SizedBox(width: width);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.fast,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: SizedBox(
        width: width,
        height: _actionSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: count * _actionSize - 4,
              height: _actionPill,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: AppRadius.all(_actionPill / 2),
                border: Border.all(color: c.borderSoft),
                boxShadow: [BoxShadow(color: c.shadow.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 2))],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reply) _ActionButton(icon: AppIcons.reply, label: l10n.chatReply, onTap: () => handlers.onReply!(message)),
                if (delete) _ActionButton(icon: AppIcons.trash, label: l10n.delete, danger: true, onTap: () => handlers.onDelete!(message)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, required this.onTap, this.danger = false});

  final AppIcons icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      tooltip: label,
      semanticLabel: label,
      builder: (context, s) => SizedBox.square(
        dimension: _actionSize,
        child: Center(
          child: AnimatedContainer(
            duration: AppDurations.fast,
            width: _actionDot,
            height: _actionDot,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: s.active ? (danger ? c.dangerTint : c.surface2) : null,
              shape: BoxShape.circle,
              border: s.focused ? Border.all(color: c.accentLine, width: 2) : null,
            ),
            child: AppIcon(icon, size: 16, strokeWidth: 1.8, color: s.active ? (danger ? c.dangerText : c.link) : c.textMuted),
          ),
        ),
      ),
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote({required this.reply, required this.meId, required this.compact, required this.onTap});

  final MessageReply reply;
  final int meId;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = quoteName(context, reply, meId);
    return Padding(
      padding: EdgeInsets.only(bottom: 6, left: compact ? 4 : 0, right: compact ? 4 : 0, top: compact ? 4 : 0),
      child: Pressable(
        onTap: onTap,
        semanticLabel: context.l10n.chatReplyingTo(name),
        builder: (context, s) => Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 160),
          padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 5),
          decoration: BoxDecoration(
            color: s.active ? c.surface3 : c.surface,
            borderRadius: AppRadius.all(AppRadius.sm),
            border: BorderDirectional(start: BorderSide(color: c.accent, width: 3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: c.accentSoft),
              ),
              Text(
                quoteText(context, reply),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeletedQuote extends StatelessWidget {
  const _DeletedQuote({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: EdgeInsets.only(bottom: 6, left: compact ? 4 : 0, right: compact ? 4 : 0, top: compact ? 4 : 0),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 10, 4),
      decoration: BoxDecoration(
        borderRadius: AppRadius.all(AppRadius.sm),
        border: BorderDirectional(start: BorderSide(color: c.border, width: 3)),
      ),
      child: Text(context.l10n.chatMessageDeleted, style: AppText.caption.copyWith(color: c.textMuted, fontStyle: FontStyle.italic)),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.doc, required this.onTap});

  final MentionedDocument doc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Pressable(
      onTap: onTap,
      semanticLabel: doc.name,
      builder: (context, s) => Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: s.active ? c.surface3 : c.surface,
          borderRadius: AppRadius.all(AppRadius.md),
          border: Border.all(color: c.borderSoft),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(documentIcon(doc.kind), size: 22, strokeWidth: 1.7, color: c.accentSoft),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                  ),
                  Text(
                    '#${doc.key} · ${doc.extension.toUpperCase()} · ${fileSizeLabel(l10n, doc.size)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small.copyWith(color: c.textMuted),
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
