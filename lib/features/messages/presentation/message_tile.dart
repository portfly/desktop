import 'package:flutter/material.dart';

import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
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
  const MessageHandlers({this.onUser, required this.onTask, required this.onDoc, required this.onActions});

  final ValueChanged<Person>? onUser;
  final ValueChanged<MentionedTask> onTask;
  final ValueChanged<MentionedDocument> onDoc;
  final ValueChanged<Message>? onActions;
}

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

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.meId, required this.first, required this.handlers});

  final Message message;
  final int meId;
  final bool first;
  final MessageHandlers handlers;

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

    return Padding(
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
                tappable,
              ],
            ),
          ),
        ],
      ),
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
