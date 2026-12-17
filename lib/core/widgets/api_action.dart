import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../network/api_exception.dart';
import '../network/error_text.dart';
import 'confirm_dialog.dart';
import 'toast.dart';

const phoneRequiredCode = 'phone_required';
const settingsSecurityRoute = '/settings/security';

/// Telefon tasdiqlanmagan — Xavfsizlik sozlamalariga taklif.
Future<void> askPhone(BuildContext context, String message) async {
  final l10n = context.l10n;
  final open = await showConfirm(context, title: l10n.phoneRequiredTitle, message: message, confirmText: l10n.phoneRequiredAction, cancelText: l10n.cancel);
  if (open && context.mounted) context.push(settingsSecurityRoute);
}

/// O'zgartiruvchi so'rov: xato toast bilan ko'rsatiladi; telefon tasdiqlanmagan bo'lsa — Xavfsizlik sozlamalariga taklif.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  final l10n = context.l10n;
  try {
    await action();
    if (context.mounted && success != null) showToast(context, success, tone: ToastTone.success);
    return true;
  } on ApiException catch (e) {
    if (!context.mounted) return false;
    if (e.code == phoneRequiredCode) {
      await askPhone(context, errorText(l10n, e));
    } else {
      showToast(context, errorText(l10n, e), tone: ToastTone.error);
    }
    return false;
  }
}
