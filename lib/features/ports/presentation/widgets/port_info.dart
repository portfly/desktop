import 'package:flutter/material.dart';

import '../../../../core/format/dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/side_pane.dart';
import '../../../../l10n/l10n.dart';
import '../../data/money_text.dart';
import '../../data/port_models.dart';
import 'port_labels.dart';
import 'port_tags.dart';

/// Portning vazifalardan tashqari ma'lumoti: tavsif, narx va egasi, jamoa. Vazifalar xulosasi ostida ko'rsatiladi.
class PortInfo extends StatelessWidget {
  const PortInfo({super.key, required this.port, required this.onTeam});

  final Port port;
  final VoidCallback onTeam;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final owner = port.isOwner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaneSection(
          label: l10n.portAbout,
          children: [
            Text(
              port.desc.isEmpty ? l10n.commonNoDescriptionYet : port.desc,
              style: AppText.caption.copyWith(color: port.desc.isEmpty ? c.textDim : c.textBody, height: 1.55),
            ),
          ],
        ),
        PaneSection(
          children: [
            PaneFact(
              label: l10n.portPrice,
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(port.isPaid ? moneyText(port.budget, port.currency) : l10n.commonNotSet),
                  if (port.paymentVerified) ...[const SizedBox(width: 6), StatusBadge(label: l10n.commonPaymentVerified, tone: BadgeTone.success)],
                ],
              ),
            ),
            if (owner && port.isPaid)
              PaneFact(
                label: l10n.portPaid,
                value: Text(l10n.portPaidOf(moneyText(port.paidAmount ?? '0', port.currency), moneyText(port.budget, port.currency))),
              ),
            PaneFact(label: l10n.commonOwner, value: Text(port.owner?.name ?? '—')),
            PaneFact(label: l10n.portVisibility, value: Text(portVisibilityLabel(l10n, port.visibility))),
            if (port.updatedAt != null) PaneFact(label: l10n.portUpdated, value: Text(context.timeAgo(port.updatedAt))),
          ],
        ),
        for (final (kind, tags) in [(PortTagKind.professions, port.professions), (PortTagKind.skills, port.skills)])
          if (tags.isNotEmpty) PaneSection(label: kind.label(l10n), children: [PortTags(tags.map((tag) => tag.name))]),
        PaneSection(
          label: '${l10n.commonTeam} · ${port.team.length}',
          trailing: AppButton.ghost(label: owner && !port.isClosed ? l10n.commonManage : l10n.portView, size: AppButtonSize.sm, onPressed: onTeam),
          gap: 6,
          children: [
            for (final member in port.team)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    UserAvatar(name: member.user.name, photo: member.user.photo, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        member.user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      member.role == 'owner' ? l10n.commonOwner : (member.title.isEmpty ? portRoleLabel(l10n, member.role) : member.title),
                      style: AppText.small.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
