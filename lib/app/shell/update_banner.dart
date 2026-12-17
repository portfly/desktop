import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/icons/app_icon.dart';
import '../../core/layout/breakpoints.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../l10n/l10n.dart';
import '../app_services.dart';

/// Yangi versiya chiqqanini aytadi; tugma shu kompyuterga mos faylni yuklab oladi.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final updates = AppServicesScope.of(context).updates;
    final c = context.colors;
    final l10n = context.l10n;
    return ValueListenableBuilder(
      valueListenable: updates,
      builder: (context, release, _) {
        if (release == null) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 8, top: 4, bottom: 4),
          decoration: BoxDecoration(
            color: c.accentTint,
            border: Border(bottom: BorderSide(color: c.borderSoft)),
          ),
          child: Row(
            children: [
              if (!context.screenSize.isCompact) ...[AppIcon(AppIcons.download, size: 18, color: c.link), const SizedBox(width: 10)],
              Expanded(
                child: Text(
                  l10n.updateAvailable(release.version),
                  style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                ),
              ),
              const SizedBox(width: 12),
              AppButton.primary(
                label: l10n.updateNow,
                size: AppButtonSize.sm,
                onPressed: () => launchUrl(release.url, mode: LaunchMode.externalApplication),
              ),
              const SizedBox(width: 4),
              AppIconButton(icon: AppIcons.x, label: l10n.updateLater, onPressed: updates.dismiss),
            ],
          ),
        );
      },
    );
  }
}
