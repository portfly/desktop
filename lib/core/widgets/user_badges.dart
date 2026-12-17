import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class UserBadges extends StatelessWidget {
  const UserBadges({super.key, required this.badges, this.size = 16});

  final List<String> badges;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final badge in badges)
          if (badge == 'verified' || badge == 'premium')
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Tooltip(
                message: badge == 'verified' ? l10n.portfolioBadgeVerified : l10n.portfolioBadgePremium,
                child: Semantics(
                  label: badge == 'verified' ? l10n.portfolioBadgeVerified : l10n.portfolioBadgePremium,
                  child: AppIcon(
                    badge == 'verified' ? AppIcons.verified : AppIcons.star,
                    size: size,
                    strokeWidth: 2,
                    color: badge == 'verified' ? c.accent : c.warning,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
