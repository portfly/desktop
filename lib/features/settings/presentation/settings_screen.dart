import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/app_settings.dart';
import '../../../app/router.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/app_menu.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/sheet_select.dart';
import '../../../core/widgets/user_badges.dart';
import '../../../l10n/l10n.dart';
import 'desktop_section.dart';
import 'plan_sheet.dart';
import '../../../core/layout/page_width.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final services = AppServicesScope.of(context);
    final auth = services.auth;
    final l10n = context.l10n;
    final c = context.colors;
    return AppScaffold(
      title: l10n.navSettings,
      body: PageWidth(
        maxWidth: kNarrowPageMaxWidth,
        builder: (context, inset) => ListView(
          padding: inset + const EdgeInsets.all(16),
          children: [
            ListenableBuilder(
              listenable: auth,
              builder: (context, _) {
                final account = auth.account;
                if (account == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: AppRadius.all(AppRadius.xl),
                      border: Border.all(color: c.borderSoft),
                    ),
                    child: Row(
                      children: [
                        UserAvatar(name: account.displayName, photo: account.photo, size: 56),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      account.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.title.copyWith(fontSize: 17, color: c.textStrong),
                                    ),
                                  ),
                                  if (account.isVerified) const UserBadges(badges: ['verified'], size: 18),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text('@${account.username}', style: AppText.caption.copyWith(color: c.textMuted)),
                                  StatusBadge(
                                    label: account.isPremium ? l10n.homePlanPremium : l10n.settingsPlanFree,
                                    tone: account.isPremium ? BadgeTone.accent : BadgeTone.neutral,
                                    icon: account.isPremium ? AppIcons.badgePremium : null,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            _NavRow(icon: AppIcons.user, title: l10n.navProfile, hint: l10n.settingsProfileHint, onTap: () => context.push(AppRoutes.settingsProfile)),
            const SizedBox(height: 8),
            _NavRow(icon: AppIcons.lock, title: l10n.settingsSecurity, hint: l10n.settingsSecurityHint, onTap: () => context.push(AppRoutes.settingsSecurity)),
            const SizedBox(height: 8),
            _NavRow(icon: AppIcons.creditCard, title: l10n.settingsBilling, hint: l10n.settingsBillingHint, onTap: () => showPlanSheet(context)),
            const SizedBox(height: 8),
            _NavRow(
              icon: AppIcons.folder,
              title: l10n.settingsLimitStorage,
              hint: l10n.settingsStorageHint,
              onTap: () => context.push(AppRoutes.settingsStorage),
            ),
            if (services.window.supported) ...[const SizedBox(height: 24), const DesktopSection()],
            const SizedBox(height: 24),
            Text(l10n.settingsAppearance, style: AppText.title.copyWith(color: c.textStrong)),
            const SizedBox(height: 12),
            Text(l10n.theme, style: AppText.caption.copyWith(color: c.textMuted)),
            const SizedBox(height: 7),
            SegmentedControl<ThemeMode>(
              expand: true,
              value: settings.themeMode,
              onChanged: (mode) => settings.themeMode = mode,
              options: [
                ChoiceOption(value: ThemeMode.system, label: l10n.themeSystem),
                ChoiceOption(value: ThemeMode.light, label: l10n.themeLight),
                ChoiceOption(value: ThemeMode.dark, label: l10n.themeDark),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.language, style: AppText.caption.copyWith(color: c.textMuted)),
            const SizedBox(height: 7),
            Builder(
              builder: (field) => FieldTile(
                text: AppSettings.languages[settings.locale.languageCode],
                placeholder: l10n.language,
                onTap: () async {
                  final anchor = anchorOf(field);
                  final code = await showAppMenu<String>(
                    field,
                    anchor: anchor,
                    width: anchor.width,
                    items: [
                      for (final e in AppSettings.languages.entries) AppMenuItem(value: e.key, label: e.value, selected: e.key == settings.locale.languageCode),
                    ],
                  );
                  if (code != null) settings.locale = Locale(code);
                },
              ),
            ),
            ValueListenableBuilder(
              valueListenable: services.updates.version,
              builder: (context, version, _) => version.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(l10n.settingsDesktopVersion(version), style: AppText.small.copyWith(color: c.textDim)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.icon, required this.title, required this.hint, required this.onTap});

  final AppIcons icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: title,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: state.active ? c.surface2 : c.surface,
          borderRadius: AppRadius.all(AppRadius.xl),
          border: Border.all(color: c.borderSoft),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.accentTint, borderRadius: AppRadius.all(AppRadius.md)),
              alignment: Alignment.center,
              child: AppIcon(icon, size: 19, color: c.accentSoft),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: c.textStrong),
                  ),
                  const SizedBox(height: 2),
                  Text(hint, style: AppText.caption.copyWith(color: c.textMuted, height: 1.4)),
                ],
              ),
            ),
            AppIcon(AppIcons.chevronRight, size: 18, color: c.textFaint),
          ],
        ),
      ),
    );
  }
}
