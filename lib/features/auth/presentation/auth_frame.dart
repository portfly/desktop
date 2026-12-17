import 'package:flutter/material.dart';

import '../../../app/shell/top_bar_tools.dart';
import '../../../app/shell/window_caption.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_logo.dart';

class AuthFrame extends StatelessWidget {
  const AuthFrame({super.key, required this.title, required this.hint, required this.children});

  final String title;
  final String hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Column(
        children: [
          const WindowCaption(),
          const SafeArea(
            bottom: false,
            child: Align(alignment: AlignmentDirectional.centerEnd, child: LanguageButton()),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: BrandLogo(size: 40, showName: false)),
                      const SizedBox(height: 20),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppText.h1.copyWith(color: c.textStrong),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: AppText.body.copyWith(color: c.textMuted),
                      ),
                      const SizedBox(height: 24),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = message;
    if (text == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.dangerTint, borderRadius: AppRadius.all(AppRadius.md)),
      child: Text(text, style: AppText.caption.copyWith(color: c.dangerText)),
    );
  }
}

class AuthLink extends StatelessWidget {
  const AuthLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: context.colors.link),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}
