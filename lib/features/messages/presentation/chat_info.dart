import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../../tasks/application/task_dates.dart';
import '../../tasks/data/task_models.dart';
import '../data/message_models.dart';
import 'chat_format.dart';
import 'chat_image.dart';
import 'message_tile.dart';

Future<void> showPortInfo(BuildContext context, PortRef port, int meId) {
  final router = GoRouter.of(context);
  return showAppModal<void>(
    context,
    builder: (ctx) {
      final c = ctx.colors;
      final l10n = ctx.l10n;
      final due = dateOfIso(port.deadline);
      return AppModal(
        title: port.name,
        subtitle: l10n.commonMembersCount(port.team.length),
        footer: ModalActions(
          children: [
            AppButton.ghost(label: l10n.close, onPressed: () => Navigator.pop(ctx)),
            AppButton.primary(
              label: l10n.commonOpenPort,
              iconRight: AppIcons.arrowRight,
              onPressed: () {
                Navigator.pop(ctx);
                router.push(AppRoutes.port(port.uid));
              },
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (port.closed) ...[StatusBadge(label: l10n.commonCompleted, icon: AppIcons.lock), const SizedBox(height: 10)],
            Text(port.desc.isEmpty ? l10n.commonNoDescriptionYet : port.desc, style: AppText.body.copyWith(color: c.textBody, height: 1.5)),
            if (due != null) ...[const SizedBox(height: 10), Text(l10n.chatPortDue(ctx.formatDate(due)), style: AppText.caption.copyWith(color: c.textMuted))],
            const SizedBox(height: 16),
            SectionLabel(l10n.commonMembers),
            const SizedBox(height: 8),
            for (final m in port.team)
              Semantics(
                label: m.user.name,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      UserAvatar(name: m.user.name, photo: m.user.photo, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.user.id == meId ? l10n.chatMemberYou(m.user.name) : m.user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                            ),
                            Text(
                              m.title.isNotEmpty ? m.title : (m.isOwner ? l10n.commonOwner : l10n.commonMember),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.small.copyWith(color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Text('@${m.user.username}', style: AppText.small.copyWith(color: c.textFaint)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

Future<void> showDocumentInfo(BuildContext context, MentionedDocument doc, PortRef port) {
  final router = GoRouter.of(context);
  return showAppModal<void>(
    context,
    builder: (ctx) {
      final c = ctx.colors;
      final l10n = ctx.l10n;
      return AppModal(
        title: doc.name,
        subtitle: '#${doc.key}',
        footer: ModalActions(
          children: [
            AppButton.ghost(label: l10n.close, onPressed: () => Navigator.pop(ctx)),
            AppButton.primary(
              label: l10n.chatOpenInPort,
              onPressed: () {
                Navigator.pop(ctx);
                router.push('${AppRoutes.port(port.uid)}?tab=documents');
              },
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (doc.isImage)
              Pressable(
                onTap: () => showImageViewer(ctx, '/ports/documents/${doc.id}/download/?inline=1', doc.name),
                semanticLabel: doc.name,
                builder: (context, _) => ClipRRect(
                  borderRadius: AppRadius.all(AppRadius.lg),
                  child: ChatImage(path: '/ports/documents/${doc.id}/download/?inline=1', title: doc.name, maxWidth: 480),
                ),
              )
            else
              Row(
                children: [
                  AppIcon(documentIcon(doc.kind), size: 36, strokeWidth: 1.5, color: c.accentSoft),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      doc.name,
                      style: AppText.bodyLg.copyWith(fontWeight: FontWeight.w600, color: c.text),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Text('${doc.extension.toUpperCase()} · ${fileSizeLabel(l10n, doc.size)}', style: AppText.caption.copyWith(color: c.textMuted)),
          ],
        ),
      );
    },
  );
}
