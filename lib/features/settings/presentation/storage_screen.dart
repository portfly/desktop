import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_services.dart';
import '../../../app/router.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/layout/page_width.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/side_pane.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/l10n.dart';
import '../data/plan_rows.dart';
import '../data/settings_api.dart';
import '../data/settings_models.dart';
import 'plan_sheet.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  late final _services = AppServicesScope.of(context);
  late final SettingsApi _api = SettingsApi(_services.api);
  StorageData? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _api.storage();
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(title: l10n.settingsLimitStorage, body: _body(l10n));
  }

  Widget _body(AppLocalizations l10n) {
    final data = _data;
    if (data == null) {
      if (_loading) {
        return Center(
          child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4, color: context.colors.accent)),
        );
      }
      return Center(
        child: ErrorState(
          error: _error,
          onRetry: () {
            setState(() => _loading = true);
            _load();
          },
        ),
      );
    }
    final c = context.colors;
    return RefreshIndicator(
      color: c.accent,
      onRefresh: _load,
      child: PageWidth(
        maxWidth: kNarrowPageMaxWidth,
        builder: (context, inset) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: inset + const EdgeInsets.all(16),
          children: [
            Text(l10n.settingsStorageByPortHint, style: AppText.caption.copyWith(color: c.textMuted, height: 1.5)),
            const SizedBox(height: 12),
            _total(l10n, data),
            const SizedBox(height: 20),
            if (data.ports.isEmpty)
              PaneCard(
                child: EmptyState(icon: AppIcons.folder, title: l10n.settingsStorageEmpty, hint: l10n.settingsStorageEmptyHint),
              )
            else ...[
              SectionLabel(l10n.settingsStorageByPort),
              const SizedBox(height: 8),
              PaneCard(
                child: Column(
                  children: [for (final (index, port) in data.ports.indexed) _PortRow(port: port, used: data.used, last: index == data.ports.length - 1)],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _total(AppLocalizations l10n, StorageData data) {
    final c = context.colors;
    final limit = data.limit;
    final upsell = !(_services.auth.account?.isPremium ?? false) && data.premiumLimit != null;
    return PaneCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  formatBytes(data.used),
                  textDirection: TextDirection.ltr,
                  style: AppText.h2.copyWith(color: c.textStrong),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.settingsStorageOf(limit == null ? l10n.settingsUnlimited : formatBytes(limit)),
                    style: AppText.caption.copyWith(color: c.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: AppRadius.all(3),
              child: LinearProgressIndicator(
                value: limit == null || limit == 0 ? 0 : (data.used / limit).clamp(0, 1).toDouble(),
                minHeight: 6,
                backgroundColor: c.surface3,
                color: data.full ? c.danger : c.accent,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 6,
              children: [_part(l10n.portTabDocuments, data.documentsBytes), _part(l10n.settingsStorageChatImagesTitle, data.imagesBytes)],
            ),
            if (upsell) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => showPlanSheet(context),
                borderRadius: AppRadius.all(AppRadius.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l10n.settingsStorageUpsell(formatBytes(data.premiumLimit!)), style: AppText.caption.copyWith(color: c.textMuted)),
                      ),
                      Text(
                        l10n.settingsSeePremium,
                        style: AppText.caption.copyWith(color: c.accent, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _part(String label, int bytes) {
    final c = context.colors;
    return Text.rich(
      TextSpan(
        text: '$label ',
        children: [
          TextSpan(
            text: formatBytes(bytes),
            style: TextStyle(fontWeight: FontWeight.w600, color: c.textStrong),
          ),
        ],
      ),
      style: AppText.caption.copyWith(color: c.textSecondary),
    );
  }
}

class _PortRow extends StatelessWidget {
  const _PortRow({required this.port, required this.used, required this.last});

  final PortStorage port;
  final int used;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final meta = [
      if (port.documents > 0) '${l10n.portDocCount(port.documents)} · ${formatBytes(port.documentsBytes)}',
      if (port.imagesBytes > 0) l10n.settingsStorageChatImages(formatBytes(port.imagesBytes)),
    ].join(' · ');
    return InkWell(
      onTap: () => context.go('${AppRoutes.port(port.uid)}?tab=documents'),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: c.borderSoft)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          port.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.textStrong),
                        ),
                      ),
                      if (port.closed) ...[const SizedBox(width: 8), StatusBadge(label: l10n.commonCompleted)],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(meta, style: AppText.caption.copyWith(color: c.textMuted)),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: ClipRRect(
                      borderRadius: AppRadius.all(2),
                      child: LinearProgressIndicator(
                        value: used == 0 ? 0 : (port.total / used).clamp(0, 1).toDouble(),
                        minHeight: 4,
                        backgroundColor: c.surface3,
                        color: c.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatBytes(port.total),
              textDirection: TextDirection.ltr,
              style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: c.textSecondary),
            ),
            const SizedBox(width: 4),
            AppIcon(AppIcons.chevronRight, size: 16, color: c.textDim),
          ],
        ),
      ),
    );
  }
}
