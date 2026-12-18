import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_menu.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/display.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../application/mentions.dart';
import 'message_tile.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focus,
    required this.suggestions,
    required this.onPick,
    required this.onSend,
    required this.onAttach,
    required this.onPaste,
    required this.onChanged,
    required this.sending,
    required this.editing,
    required this.onCancelEdit,
    required this.attachmentPath,
    required this.onRemoveAttachment,
    this.reply,
    this.onCancelReply,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final List<MentionOption> suggestions;
  final ValueChanged<MentionOption> onPick;
  final VoidCallback onSend;
  final ValueChanged<Rect> onAttach;
  final VoidCallback onPaste;
  final ValueChanged<String> onChanged;
  final bool sending;
  final bool editing;
  final VoidCallback onCancelEdit;
  final String? attachmentPath;
  final VoidCallback onRemoveAttachment;
  final ({String name, String text})? reply;
  final VoidCallback? onCancelReply;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final enterSends = context.hasPrecisePointer;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.borderSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (suggestions.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: AppRadius.all(AppRadius.lg),
                  border: Border.all(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [for (final o in suggestions) _SuggestionRow(option: o, onTap: () => onPick(o))],
                ),
              ),
            if (editing)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    AppIcon(AppIcons.edit, size: 14, color: c.accentSoft),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.chatEditing,
                        style: AppText.caption.copyWith(color: c.accentSoft, fontWeight: FontWeight.w600),
                      ),
                    ),
                    AppIconButton(icon: AppIcons.x, label: l10n.cancel, size: 36, iconSize: 16, onPressed: onCancelEdit),
                  ],
                ),
              ),
            if (reply != null && !editing)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    AppIcon(AppIcons.reply, size: 16, color: c.accentSoft),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        decoration: BoxDecoration(
                          border: BorderDirectional(start: BorderSide(color: c.accent, width: 3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.chatReplyingTo(reply!.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(color: c.accentSoft, fontWeight: FontWeight.w600),
                            ),
                            if (reply!.text.isNotEmpty)
                              Text(
                                reply!.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.small.copyWith(color: c.textMuted),
                              ),
                          ],
                        ),
                      ),
                    ),
                    AppIconButton(icon: AppIcons.x, label: l10n.chatCancelReply, size: 36, iconSize: 16, onPressed: onCancelReply),
                  ],
                ),
              ),
            if (attachmentPath != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadius.all(AppRadius.sm),
                      child: Image.file(
                        File(attachmentPath!),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(width: 48, height: 48, color: c.surface3),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        attachmentPath!.split(RegExp(r'[\\/]')).last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                    AppIconButton(icon: AppIcons.x, label: l10n.chatRemoveImage, onPressed: onRemoveAttachment),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!editing)
                  Builder(
                    builder: (button) =>
                        AppIconButton(icon: AppIcons.paperclip, label: l10n.chatAttach, onPressed: sending ? null : () => onAttach(anchorOf(button))),
                  ),
                Expanded(
                  child: CallbackShortcuts(
                    bindings: {
                      if (enterSends) const SingleActivator(LogicalKeyboardKey.enter): onSend,
                      const SingleActivator(LogicalKeyboardKey.keyV, control: true): onPaste,
                      const SingleActivator(LogicalKeyboardKey.keyV, meta: true): onPaste,
                      if (editing) const SingleActivator(LogicalKeyboardKey.escape): onCancelEdit,
                      if (!editing && reply != null && onCancelReply != null) const SingleActivator(LogicalKeyboardKey.escape): onCancelReply!,
                    },
                    child: AppTextField(
                      controller: controller,
                      focusNode: focus,
                      hint: l10n.chatWriteHint,
                      maxLines: 2,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: onChanged,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _SendButton(busy: sending, label: editing ? l10n.save : l10n.chatSend, onTap: onSend),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.busy, required this.label, required this.onTap});

  final bool busy;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: busy ? null : onTap,
      tooltip: label,
      semanticLabel: label,
      builder: (context, s) => Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: s.active ? c.accentHover : c.accent, shape: BoxShape.circle),
        child: Center(
          child: busy
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const AppIcon(AppIcons.send, size: 20, strokeWidth: 2, color: Colors.white),
        ),
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.option, required this.onTap});

  final MentionOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: option.label,
      builder: (context, s) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        color: s.active ? c.surface2 : Colors.transparent,
        child: Row(
          children: [
            if (option.person != null)
              UserAvatar(name: option.label, photo: option.person!.photo, size: 26)
            else
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: c.surface3, borderRadius: AppRadius.all(8)),
                child: Center(
                  child: AppIcon(option.isTask ? AppIcons.checkCircle : documentIcon(option.kind), size: 14, strokeWidth: 1.8, color: c.accentSoft),
                ),
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                option.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: c.text),
              ),
            ),
            const SizedBox(width: 8),
            Text(option.hint, style: AppText.small.copyWith(color: c.textMuted)),
          ],
        ),
      ),
    );
  }
}
