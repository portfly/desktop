import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/icons/app_icon.dart';
import '../../core/layout/breakpoints.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/pressable.dart';
import '../../l10n/l10n.dart';
import 'top_bar_tools.dart';
import 'window_caption.dart';

/// Asosiy navigatsiya ichidagi sahifalarni belgilaydi: keng ekranda ular o'z sarlavha panelini ko'rsatmaydi.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required super.child});

  static bool contains(BuildContext context) => context.getInheritedWidgetOfExactType<ShellScope>() != null;

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.floating,
    this.onBack,
    this.showTools = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;
  final Widget? floating;

  final VoidCallback? onBack;
  final bool showTools;

  @override
  Widget build(BuildContext context) {
    final back = onBack ?? (context.canPop() ? () => context.pop() : null);
    final underNav = !context.screenSize.isCompact && (back == null || ShellScope.contains(context));
    final showBar = !underNav || actions.isNotEmpty;
    final bar = SafeArea(
      bottom: false,
      top: !underNav,
      child: AppTopBar(title: title, subtitle: subtitle, actions: actions, showTools: showTools && !underNav, onBack: back),
    );
    return Scaffold(
      floatingActionButton: floating,
      body: Column(
        children: [
          if (showBar) back == null ? bar : ColoredBox(color: context.colors.surface, child: bar),
          Expanded(
            child: SafeArea(bottom: false, top: !underNav && !showBar, child: body),
          ),
        ],
      ),
    );
  }
}

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, required this.title, this.subtitle, this.actions = const [], this.onBack, this.showTools = true});

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool showTools;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final compact = context.screenSize.isCompact;
    final titleStyle = onBack == null ? AppText.h2.copyWith(color: c.textStrong) : AppText.title.copyWith(fontWeight: FontWeight.w600, color: c.text);
    final corner = onBack != null && !compact;

    return WindowCaption(
      height: onBack == null ? 52 : kHeaderHeight,
      padding: compact ? 16 : AppSpace.page,
      start: corner ? 0 : null,
      child: Row(
        children: [
          if (corner) ...[
            _CornerBack(onTap: onBack!),
            const SizedBox(width: 12),
          ] else if (onBack != null) ...[
            AppIconButton(icon: AppIcons.chevronLeft, label: context.l10n.back, size: 40, onPressed: onBack),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  flex: 3,
                  child: IgnorePointer(
                    child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle),
                  ),
                ),
                if (!compact && subtitle != null && subtitle!.isNotEmpty)
                  Flexible(
                    flex: 2,
                    child: IgnorePointer(
                      child: Text(
                        '  ·  $subtitle',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(fontWeight: FontWeight.w400, color: c.textMuted),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (final action in actions) Padding(padding: const EdgeInsetsDirectional.only(start: 4), child: action),
          if (showTools) ...[const SizedBox(width: 4), TopBarTools(compact: compact)],
        ],
      ),
    );
  }
}

class _CornerBack extends StatelessWidget {
  const _CornerBack({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: context.l10n.back,
      builder: (context, s) => AnimatedContainer(
        duration: AppDurations.fast,
        width: 56,
        height: kHeaderHeight,
        alignment: Alignment.center,
        color: s.pressed ? c.surface3 : (s.active ? c.surface2 : Colors.transparent),
        child: AppIcon(AppIcons.chevronLeft, size: 22, color: s.active ? c.text : c.textSecondary),
      ),
    );
  }
}
