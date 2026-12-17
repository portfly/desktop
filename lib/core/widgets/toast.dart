import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

enum ToastTone { success, error, info }

void showToast(BuildContext context, String message, {ToastTone tone = ToastTone.info}) {
  final c = context.colors;
  final width = MediaQuery.sizeOf(context).width;
  final (AppIcons icon, Color color) = switch (tone) {
    ToastTone.success => (AppIcons.checkCircle, c.success),
    ToastTone.error => (AppIcons.alertTriangle, c.dangerText),
    ToastTone.info => (AppIcons.infoCircle, c.info),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: width >= 640 ? 380 : null,
        elevation: 8,
        backgroundColor: c.textStrong,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.all(AppRadius.lg)),
        content: Row(
          children: [
            AppIcon(icon, size: 18, strokeWidth: 2, color: Color.lerp(color, Colors.white, context.isDark ? 0 : 0.35)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppText.body.copyWith(color: c.bg, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
}
