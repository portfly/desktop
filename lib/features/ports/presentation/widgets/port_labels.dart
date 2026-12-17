import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/widgets/display.dart';
import '../../../../l10n/l10n.dart';

const portCurrency = 'USD';

const portStatuses = ['track', 'risk', 'review', 'done'];
const portVisibilities = ['public', 'link', 'private'];

String portStatusLabel(AppLocalizations l10n, String status) => switch (status) {
  'track' => l10n.portStatusTrack,
  'risk' => l10n.portStatusRisk,
  'review' => l10n.commonInReview,
  'done' => l10n.commonCompleted,
  _ => status,
};

BadgeTone portStatusTone(String status) => switch (status) {
  'track' => BadgeTone.success,
  'risk' => BadgeTone.danger,
  'review' => BadgeTone.info,
  _ => BadgeTone.neutral,
};

Color portStatusColor(String status) => switch (status) {
  'track' => AppColors.statusGreen,
  'risk' => AppColors.statusRed,
  'review' => AppColors.statusAmber,
  _ => AppColors.statusGray,
};

String portVisibilityLabel(AppLocalizations l10n, String value) => switch (value) {
  'public' => l10n.portVisibilityPublic,
  'link' => l10n.portVisibilityLink,
  _ => l10n.portVisibilityPrivate,
};

String portVisibilityHint(AppLocalizations l10n, String value) => switch (value) {
  'public' => l10n.portVisibilityPublicHint,
  'link' => l10n.portVisibilityLinkHint,
  _ => l10n.portVisibilityPrivateHint,
};

AppIcons portVisibilityIcon(String value) => switch (value) {
  'public' => AppIcons.globe,
  'link' => AppIcons.link,
  _ => AppIcons.lock,
};

String portRoleLabel(AppLocalizations l10n, String role) => switch (role) {
  'owner' => l10n.commonOwner,
  'admin' => l10n.portRoleAdmin,
  _ => l10n.commonMember,
};

String portDaysText(AppLocalizations l10n, int days) => l10n.commonDaysCount(days);

String dateText(DateTime value) => '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
