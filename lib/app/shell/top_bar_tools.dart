import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/icons/app_icon.dart';
import '../../core/layout/breakpoints.dart';
import '../../core/layout/toolbar_density.dart';
import '../../core/platform/update_checker.dart';
import '../../core/platform/update_installer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/display.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/l10n.dart';
import '../app_services.dart';
import '../app_settings.dart';
import '../router.dart';

class TopBarTools extends StatelessWidget {
  const TopBarTools({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final services = AppServicesScope.of(context);
    final settings = AppSettingsScope.of(context);
    final l10n = context.l10n;
    final size = compact ? 38.0 : 36.0;
    final gap = ToolbarDensity.of(context) == null ? 4.0 : 0.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact) UpdateButton(size: size, gap: gap + 4),
        if (!compact && services.window.supported) ...[
          AppIconButton(
            icon: AppIcons.fullscreen,
            label: '${settings.fullscreen ? l10n.exitFullScreen : l10n.fullScreen} (F11)',
            size: size,
            color: settings.fullscreen ? context.colors.accentSoft : null,
            onPressed: settings.toggleFullscreen,
          ),
          SizedBox(width: gap),
        ],
        if (!compact) ...[ThemeToggleButton(size: size), SizedBox(width: gap + 4)],
        const _ProfileButton(),
      ],
    );
  }
}

const _updateLabelWidth = 1100.0;

/// Yangi versiya chiqqanda yuqori panelda turadi: keng oynada yozuvi bilan, torida faqat ikonka. Bosilganda yangilanish ilova ichida yuklanib o'rnatiladi.
class UpdateButton extends StatelessWidget {
  const UpdateButton({super.key, this.size = 36, this.gap = 8});

  final double size;
  final double gap;

  Future<void> _install(BuildContext context, AppRelease release) async {
    final services = AppServicesScope.of(context);
    final failed = context.l10n.updateFailed;
    final done = await services.installer.install(release, quit: services.window.quit);
    if (!done && context.mounted) showToast(context, failed, tone: ToastTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServicesScope.of(context);
    final installer = services.installer;
    return ListenableBuilder(
      listenable: Listenable.merge([services.updates, installer]),
      builder: (context, _) {
        final release = services.updates.value;
        if (release == null) return const SizedBox.shrink();
        final c = context.colors;
        final l10n = context.l10n;
        final stage = installer.stage;
        final busy = stage != UpdateStage.idle;
        final label = switch (stage) {
          UpdateStage.downloading => switch (installer.progress) {
            final share? => l10n.updateDownloading('${(share * 100).round()}'),
            null => l10n.updateDownloadingPlain,
          },
          UpdateStage.installing => l10n.updateInstalling,
          UpdateStage.idle => l10n.updateInstall(release.version),
        };
        final wide = MediaQuery.sizeOf(context).width >= _updateLabelWidth;
        final height = ToolbarDensity.of(context)?.height ?? context.tap(size);
        final icon = busy
            ? SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2, value: stage == UpdateStage.downloading ? installer.progress : null, color: c.link),
              )
            : AppIcon(AppIcons.download, size: 18, strokeWidth: 2, color: c.link);
        return Padding(
          padding: EdgeInsetsDirectional.only(end: gap),
          child: Pressable(
            onTap: busy ? null : () => _install(context, release),
            tooltip: wide ? l10n.updateAvailable(release.version) : label,
            semanticLabel: label,
            builder: (context, s) => AnimatedContainer(
              duration: AppDurations.fast,
              height: height,
              width: wide ? null : height,
              padding: wide ? const EdgeInsets.symmetric(horizontal: 12) : null,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.accentTint,
                borderRadius: AppRadius.all(AppRadius.md),
                border: Border.all(color: s.active ? c.accentLine : Colors.transparent),
              ),
              child: wide
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon,
                        const SizedBox(width: 8),
                        Text(
                          label,
                          maxLines: 1,
                          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.link),
                        ),
                      ],
                    )
                  : icon,
            ),
          ),
        );
      },
    );
  }
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = context.isDark;
    return AppIconButton(
      icon: dark ? AppIcons.sun : AppIcons.moon,
      label: dark ? l10n.lightTheme : l10n.darkTheme,
      size: size,
      onPressed: () => AppSettingsScope.of(context).toggleTheme(Theme.of(context).brightness),
    );
  }
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    return _MenuAnchorButton(
      tooltip: context.l10n.language,
      items: (context) => _languageItems(context, settings),
      onSelected: (value) => settings.locale = Locale(value.substring(5)),
      child: (active) => AnimatedContainer(
        duration: AppDurations.fast,
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: active ? context.colors.surface2 : Colors.transparent, borderRadius: AppRadius.all(AppRadius.md)),
        child: AppIcon(AppIcons.globe, size: 19, strokeWidth: 1.8, color: active ? context.colors.text : context.colors.textMuted),
      ),
    );
  }
}

List<PopupMenuEntry<String>> _languageItems(BuildContext context, AppSettings settings) {
  final c = context.colors;
  return [
    for (final MapEntry(key: code, value: name) in AppSettings.languages.entries)
      PopupMenuItem<String>(
        value: 'lang:$code',
        height: context.tap(40, 48),
        child: Row(
          children: [
            Expanded(
              child: Text(name, style: AppText.body.copyWith(color: c.text)),
            ),
            if (settings.locale.languageCode == code) AppIcon(AppIcons.check, size: 16, strokeWidth: 2.2, color: c.accentSoft),
          ],
        ),
      ),
  ];
}

class _MenuAnchorButton extends StatelessWidget {
  const _MenuAnchorButton({required this.tooltip, required this.items, required this.onSelected, required this.child});

  final String tooltip;
  final List<PopupMenuEntry<String>> Function(BuildContext context) items;
  final ValueChanged<String> onSelected;
  final Widget Function(bool active) child;

  Future<void> _open(BuildContext context) async {
    final box = context.findRenderObject()! as RenderBox;
    final overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final rect = Rect.fromPoints(
      box.localToGlobal(Offset(0, box.size.height + 6), ancestor: overlay),
      box.localToGlobal(box.size.bottomRight(const Offset(0, 6)), ancestor: overlay),
    );
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(rect, Offset.zero & overlay.size),
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 280),
      items: items(context),
    );
    if (selected != null) onSelected(selected);
  }

  @override
  Widget build(BuildContext context) {
    final min = context.isTouch ? kTouchTarget : 0.0;
    return Pressable(
      onTap: () => _open(context),
      tooltip: tooltip,
      builder: (context, s) => ConstrainedBox(
        constraints: BoxConstraints(minWidth: min, minHeight: min),
        child: Center(widthFactor: 1, heightFactor: 1, child: child(s.active || s.focused)),
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton();

  PopupMenuItem<String> _item(BuildContext context, String value, AppIcons icon, String label, {bool danger = false}) {
    final c = context.colors;
    return PopupMenuItem<String>(
      value: value,
      height: context.tap(44, 48),
      child: Row(
        children: [
          AppIcon(icon, size: 18, color: danger ? c.dangerText : c.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body.copyWith(color: danger ? c.dangerText : c.text),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServicesScope.of(context);
    final l10n = context.l10n;
    final c = context.colors;
    return ListenableBuilder(
      listenable: services.auth,
      builder: (context, _) {
        final account = services.auth.account;
        final name = account?.displayName ?? '';
        return _MenuAnchorButton(
          tooltip: name,
          items: (context) => [
            PopupMenuItem<String>(
              enabled: false,
              height: 64,
              child: Row(
                children: [
                  UserAvatar(name: name, photo: account?.photo, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
                        ),
                        Text(
                          '@${account?.username ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.small.copyWith(color: c.textDim),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            _item(context, 'settings', AppIcons.settings, l10n.navSettings),
            const PopupMenuDivider(),
            _item(context, 'logout', AppIcons.logout, l10n.logOut, danger: true),
          ],
          onSelected: (value) async {
            final route = switch (value) {
              'settings' => AppRoutes.settings,
              _ => null,
            };
            if (route != null) {
              if (GoRouterState.of(context).matchedLocation != route) context.push(route);
            } else if (value == 'logout') {
              final ok = await showConfirm(context, title: l10n.logOut, message: l10n.logOutConfirm, confirmText: l10n.logOut, cancelText: l10n.cancel);
              if (ok) await services.auth.logout();
            }
          },
          child: (active) => AnimatedContainer(
            duration: AppDurations.fast,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: active ? c.accentLine : Colors.transparent, width: 2),
            ),
            child: UserAvatar(name: name, photo: account?.photo, size: ToolbarDensity.of(context) == null ? 30 : 24),
          ),
        );
      },
    );
  }
}
