import 'package:flutter/material.dart';

import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../data/notification_models.dart';

enum _Tone { info, good, bad, neutral }

const _kindIcon = {
  'join_request': AppIcons.userPlus,
  'invite': AppIcons.userPlus,
  'invite_accepted': AppIcons.users,
  'invite_declined': AppIcons.x,
  'request_update': AppIcons.briefcase,
  'removed': AppIcons.x,
  'role_update': AppIcons.shield,
  'task_assigned': AppIcons.checkCircle,
  'mention': AppIcons.message,
  'payment_paid': AppIcons.dollar,
  'offer': AppIcons.contract,
  'offer_withdrawn': AppIcons.contract,
  'offer_answered': AppIcons.contract,
  'transfer': AppIcons.dollar,
  'revenue_paid': AppIcons.creditCard,
  'revenue_rejected': AppIcons.creditCard,
  'review_request': AppIcons.star,
  'review': AppIcons.star,
  'timer_running': AppIcons.clock,
  'timer_paused': AppIcons.pause,
  'task_idle': AppIcons.pause,
  'task_review': AppIcons.eye,
  'task_not_started': AppIcons.circle,
  'task_digest': AppIcons.list,
  'task_submitted': AppIcons.send,
  'task_returned': AppIcons.rotateCcw,
  'task_approved': AppIcons.checkCircle,
};

const _kindTone = {
  'join_request': _Tone.info,
  'invite': _Tone.info,
  'invite_accepted': _Tone.good,
  'invite_declined': _Tone.bad,
  'request_update': _Tone.neutral,
  'removed': _Tone.bad,
  'role_update': _Tone.info,
  'task_assigned': _Tone.info,
  'mention': _Tone.info,
  'payment_paid': _Tone.good,
  'offer': _Tone.good,
  'offer_withdrawn': _Tone.bad,
  'offer_answered': _Tone.neutral,
  'transfer': _Tone.good,
  'revenue_paid': _Tone.good,
  'revenue_rejected': _Tone.bad,
  'review_request': _Tone.info,
  'review': _Tone.good,
  'timer_running': _Tone.bad,
  'timer_paused': _Tone.bad,
  'task_idle': _Tone.neutral,
  'task_review': _Tone.info,
  'task_not_started': _Tone.neutral,
  'task_digest': _Tone.info,
  'task_submitted': _Tone.info,
  'task_returned': _Tone.neutral,
  'task_approved': _Tone.good,
};

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = notification;
    final tone = _kindTone[n.kind] ?? _Tone.neutral;
    final (Color tint, Color fg) = switch (tone) {
      _Tone.info => (c.infoTint, c.info),
      _Tone.good => (c.successTint, c.success),
      _Tone.bad => (c.dangerTint, c.dangerText),
      _Tone.neutral => (c.surface3, c.textMuted),
    };
    final icon = _kindIcon[n.kind] ?? AppIcons.bell;
    final actor = n.actor;
    final badge = Container(
      width: actor == null ? 36 : 18,
      height: actor == null ? 36 : 18,
      decoration: BoxDecoration(
        color: tint,
        shape: BoxShape.circle,
        border: actor == null ? null : Border.all(color: c.surface, width: 2),
      ),
      alignment: Alignment.center,
      child: AppIcon(icon, size: actor == null ? 17 : 10, strokeWidth: 2, color: fg),
    );
    return Pressable(
      onTap: onTap,
      semanticLabel: n.title,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: state.active ? c.surface2 : (n.isRead ? c.surface : c.accentTint.withValues(alpha: c.accentTint.a * 0.5)),
          borderRadius: AppRadius.all(AppRadius.lg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: actor == null
                  ? Center(child: badge)
                  : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        UserAvatar(name: actor.name, photo: actor.photo, size: 38),
                        PositionedDirectional(end: -4, bottom: -4, child: badge),
                      ],
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: AppText.body.copyWith(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700, color: c.text, height: 1.4),
                  ),
                  if (n.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: c.textMuted, height: 1.45),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(context.formatTime(n.createdAt), style: AppText.small.copyWith(color: c.textFaint)),
                const SizedBox(height: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: n.isRead ? Colors.transparent : c.accent, shape: BoxShape.circle),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
