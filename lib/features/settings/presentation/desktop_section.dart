import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/app_settings.dart';
import '../../../core/platform/autostart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/toggle_row.dart';
import '../../../l10n/l10n.dart';

/// Kompyuterga tegishli sozlamalar: ekrandagi xabarnomalar, yopilganda fonda qolish, kompyuter bilan birga ochilish.
class DesktopSection extends StatefulWidget {
  const DesktopSection({super.key, this.autostart = const Autostart()});

  final Autostart autostart;

  @override
  State<DesktopSection> createState() => _DesktopSectionState();
}

class _DesktopSectionState extends State<DesktopSection> {
  late final AppServices _services = AppServicesScope.of(context);
  bool? _autostart;

  @override
  void initState() {
    super.initState();
    _loadAutostart();
  }

  Future<void> _loadAutostart() async {
    final value = await widget.autostart.isEnabled();
    if (mounted) setState(() => _autostart = value);
  }

  Future<void> _setAutostart(bool value) async {
    setState(() => _autostart = value);
    await widget.autostart.setEnabled(value);
    await _loadAutostart();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final l10n = context.l10n;
    final c = context.colors;
    final tray = _services.desktop?.tray.available;
    final autostart = _autostart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.settingsDesktop, style: AppText.title.copyWith(color: c.textStrong)),
        const SizedBox(height: 8),
        ToggleRow(
          label: l10n.settingsDesktopAlerts,
          hint: l10n.settingsDesktopAlertsHint,
          value: settings.systemNotifications,
          onChanged: (value) => settings.systemNotifications = value,
        ),
        const SizedBox(height: 8),
        ToggleRow(
          label: l10n.settingsDesktopTimer,
          hint: l10n.settingsDesktopTimerHint,
          value: settings.timerPanel,
          onChanged: (value) => settings.timerPanel = value,
        ),
        if (tray != null)
          ValueListenableBuilder(
            valueListenable: tray,
            builder: (context, available, child) => available ? child! : const SizedBox.shrink(),
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ToggleRow(
                label: l10n.settingsDesktopTray,
                hint: l10n.settingsDesktopTrayHint,
                value: settings.keepInTray,
                onChanged: (value) => settings.keepInTray = value,
              ),
            ),
          ),
        if (autostart != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ToggleRow(label: l10n.settingsDesktopAutostart, value: autostart, onChanged: _setAutostart),
          ),
        ValueListenableBuilder(
          valueListenable: _services.updates.version,
          builder: (context, version, _) => version.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(l10n.settingsDesktopVersion(version), style: AppText.small.copyWith(color: c.textDim)),
                ),
        ),
      ],
    );
  }
}
