import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Ism yonidagi belgilar, saytdagidek: hujjat bilan tasdiqlangan — tishli muhr, Premium — chamadon; logo rangida.
class UserBadges extends StatelessWidget {
  const UserBadges({super.key, required this.badges, this.size = 16});

  final List<String> badges;
  final double size;

  static Color colorOf(BuildContext context) => context.isDark ? context.colors.accentSoft : AppColors.brandBlue;

  @override
  Widget build(BuildContext context) {
    final shown = [for (final badge in badges) if (badge == 'verified' || badge == 'premium') badge];
    if (shown.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final color = colorOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final badge in shown)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Tooltip(
              message: badge == 'verified' ? l10n.portfolioBadgeVerified : l10n.portfolioBadgePremium,
              child: Semantics(
                label: badge == 'verified' ? l10n.portfolioBadgeVerified : l10n.portfolioBadgePremium,
                child: AppIcon(badge == 'verified' ? AppIcons.badgeVerified : AppIcons.badgePremium, size: size, color: color),
              ),
            ),
          ),
      ],
    );
  }
}
