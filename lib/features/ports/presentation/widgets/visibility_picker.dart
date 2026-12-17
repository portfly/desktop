import 'package:flutter/material.dart';

import '../../../../core/widgets/selection.dart';
import '../../../../l10n/l10n.dart';
import 'port_labels.dart';

class VisibilityPicker extends StatelessWidget {
  const VisibilityPicker({super.key, required this.value, required this.onChanged, this.enabled = true});

  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final v in portVisibilities) ...[
          if (v != portVisibilities.first) const SizedBox(height: 8),
          SelectTile(
            title: portVisibilityLabel(l10n, v),
            hint: portVisibilityHint(l10n, v),
            icon: portVisibilityIcon(v),
            selected: value == v,
            enabled: enabled,
            onTap: () => onChanged(v),
          ),
        ],
      ],
    );
  }
}
