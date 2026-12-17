import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../core/format/dates.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/network/json.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_modal.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/l10n.dart';
import '../data/plan_rows.dart';
import '../data/settings_api.dart';
import '../data/settings_models.dart';

Future<void> showPlanSheet(BuildContext context) {
  final services = AppServicesScope.of(context);
  final limits = services.auth.account?.json.object('limits') ?? const <String, Object?>{};
  return showAppModal<void>(
    context,
    size: ModalSize.md,
    builder: (_) => PlanSheet(
      api: SettingsApi(services.api),
      limits: limits,
      premium: services.auth.account?.isPremium ?? false,
      premiumUntil: services.auth.account?.json.date('premium_until'),
    ),
  );
}

String planLabel(AppLocalizations l10n, String key) => switch (key) {
  'max_active_ports' => l10n.settingsLimitActivePorts,
  'daily_ports' => l10n.settingsLimitDailyPorts,
  'port_max_members' => l10n.settingsLimitMembers,
  'storage_bytes' => l10n.settingsLimitStorage,
  'daily_invites' => l10n.settingsLimitInvites,
  'daily_requests' => l10n.settingsLimitRequests,
  'open_requests' => l10n.settingsLimitOpenRequests,
  'portfolio_max_projects' => l10n.settingsLimitProjects,
  'portfolio_project_max_photos' => l10n.settingsLimitPhotos,
  'portfolio_max_featured' => l10n.settingsLimitFeatured,
  'portfolio_max_skills' => l10n.settingsLimitSkills,
  'portfolio_analytics_days' => l10n.settingsLimitAnalyticsDays,
  'portfolio_analytics_sources' => l10n.commonTrafficSources,
  _ => key,
};

String usageLabel(AppLocalizations l10n, String key) => switch (key) {
  'storage_bytes' => l10n.settingsLimitStorage,
  'max_active_ports' => l10n.settingsLimitActivePorts,
  'daily_ports' => l10n.settingsUsagePorts,
  'daily_requests' => l10n.settingsUsageRequests,
  'open_requests' => l10n.settingsUsageOpenRequests,
  'daily_invites' => l10n.settingsUsageInvites,
  'portfolio_max_projects' => l10n.settingsLimitProjects,
  'portfolio_max_skills' => l10n.settingsLimitSkills,
  _ => key,
};

String planValue(AppLocalizations l10n, Object? value, PlanFormat format) {
  if (format == PlanFormat.flag) return value == true ? '✓' : '—';
  if (value == null) return l10n.settingsUnlimited;
  final number = value as num;
  return switch (format) {
    PlanFormat.bytes => formatBytes(number),
    PlanFormat.days => l10n.commonDaysCount(number.toInt()),
    _ => '${number.toInt()}',
  };
}

class PlanSheet extends StatefulWidget {
  const PlanSheet({super.key, required this.api, required this.limits, required this.premium, required this.premiumUntil});

  final SettingsApi api;
  final Json limits;
  final bool premium;
  final DateTime? premiumUntil;

  @override
  State<PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<PlanSheet> {
  late Future<PlanData> _future = widget.api.plan(widget.limits);

  void _retry() => setState(() => _future = widget.api.plan(widget.limits));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return AppModal(
      title: l10n.settingsPlanTitle,
      child: FutureBuilder<PlanData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: ErrorState(error: snapshot.error, onRetry: _retry),
            );
          }
          final data = snapshot.data;
          if (data == null) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent)),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(widget.premium ? l10n.homePlanPremium : l10n.settingsPlanFree, style: AppText.h2.copyWith(color: c.textStrong)),
                  const SizedBox(width: 8),
                  StatusBadge(label: l10n.settingsCurrentPlan, tone: BadgeTone.info),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.premium && widget.premiumUntil != null ? l10n.homePremiumUntil(context.formatDate(widget.premiumUntil)) : l10n.settingsPlanFreeHint,
                style: AppText.caption.copyWith(color: c.textMuted, height: 1.5),
              ),
              if (!widget.premium) ...[const SizedBox(height: 6), Text(l10n.settingsPaymentSoon, style: AppText.caption.copyWith(color: c.textDim))],
              const SizedBox(height: 20),
              for (final key in usageKeys)
                UsageBar(
                  label: usageLabel(l10n, key),
                  used: (data.usage[key] as num?)?.toInt() ?? 0,
                  limit: (data.limits[key] as num?)?.toInt(),
                  bytes: key == 'storage_bytes',
                  onTap: key == 'storage_bytes'
                      ? () {
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          router.push(AppRoutes.settingsStorage);
                        }
                      : null,
                ),
              const SizedBox(height: 20),
              SectionLabel(l10n.settingsCompare),
              const SizedBox(height: 4),
              Text(l10n.settingsCompareHint, style: AppText.small.copyWith(color: c.textDim, height: 1.45)),
              const SizedBox(height: 10),
              _CompareTable(data: data, premium: widget.premium),
            ],
          );
        },
      ),
    );
  }
}

class UsageBar extends StatelessWidget {
  const UsageBar({super.key, required this.label, required this.used, required this.limit, this.bytes = false, this.onTap});

  final String label;
  final int used;
  final int? limit;
  final bool bytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final full = limit != null && used >= limit!;
    final bar = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: AppText.caption.copyWith(color: c.textSecondary)),
              ),
              Text(
                '${bytes ? formatBytes(used) : used} / ${limit == null
                    ? '∞'
                    : bytes
                    ? formatBytes(limit!)
                    : limit}',
                textDirection: TextDirection.ltr,
                style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: full ? c.dangerText : c.text),
              ),
              if (onTap != null) ...[const SizedBox(width: 4), AppIcon(AppIcons.chevronRight, size: 16, color: c.textDim)],
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: AppRadius.all(3),
            child: LinearProgressIndicator(
              value: limit == null || limit == 0 ? 0 : (used / limit!).clamp(0, 1).toDouble(),
              minHeight: 6,
              backgroundColor: c.surface3,
              color: full ? c.danger : c.accent,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return bar;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.all(AppRadius.sm),
      child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: bar),
    );
  }
}

class _CompareTable extends StatelessWidget {
  const _CompareTable({required this.data, required this.premium});

  final PlanData data;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    Widget cell(String text, {required bool current, bool strong = false}) => Container(
      width: 84,
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      color: current ? c.accentTint : null,
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: AppText.caption.copyWith(fontWeight: strong ? FontWeight.w700 : FontWeight.w500, color: c.text),
      ),
    );
    final rows = <(String, String, String)>[
      for (final r in compareRows) (planLabel(l10n, r.key), planValue(l10n, data.free[r.key], r.format), planValue(l10n, data.premium[r.key], r.format)),
      (l10n.settingsPerkTop, '—', '✓'),
      (l10n.settingsPerkSearch, '—', '✓'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: c.borderSoft),
        borderRadius: AppRadius.all(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(child: SizedBox()),
              cell(l10n.settingsPlanFree, current: !premium, strong: true),
              cell(l10n.homePlanPremium, current: premium, strong: true),
            ],
          ),
          for (final (label, free, plus) in rows)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.borderSoft)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Text(label, style: AppText.caption.copyWith(color: c.textSecondary)),
                      ),
                    ),
                    cell(free, current: !premium),
                    cell(plus, current: premium, strong: true),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
