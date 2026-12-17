import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import '../../messages/presentation/chat_format.dart';
import '../../messages/presentation/chat_image.dart';
import '../data/task_models.dart';

const taskMaxImages = 10;

const _tileWidth = 112.0;
const _tileHeight = 96.0;

/// Vazifa rasmlari: TaskDetail'da ko'rish, TaskEditor'da (onAdd berilsa) qo'shish va olib tashlash. `files` — hali yuklanmaganlari.
class TaskImages extends StatelessWidget {
  const TaskImages({super.key, required this.images, this.files = const [], this.onAdd, this.onRemove, this.onRemoveFile, this.busy = false});

  final List<TaskImage> images;
  final List<String> files;
  final VoidCallback? onAdd;
  final ValueChanged<TaskImage>? onRemove;
  final ValueChanged<String>? onRemoveFile;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final blank = ColoredBox(color: c.surface3);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, image) in images.indexed)
          _Tile(
            onRemove: onRemove == null || busy ? null : () => onRemove!(image),
            child: Pressable(
              onTap: () => showImageViewer(context, image.url, l10n.taskImageNumber('${i + 1}')),
              semanticLabel: l10n.taskImageNumber('${i + 1}'),
              builder: (context, s) => CachedNetworkImage(
                imageUrl: absoluteUrl(image.url),
                cacheKey: absoluteUrl(image.url),
                httpHeaders: authHeaders(context),
                width: _tileWidth,
                height: _tileHeight,
                fit: BoxFit.cover,
                placeholder: (_, _) => blank,
                errorWidget: (_, _, _) => blank,
              ),
            ),
          ),
        for (final path in files)
          _Tile(
            onRemove: onRemoveFile == null || busy ? null : () => onRemoveFile!(path),
            child: Image.file(
              File(path),
              width: _tileWidth,
              height: _tileHeight,
              cacheHeight: (_tileHeight * 3).round(),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => blank,
            ),
          ),
        if (onAdd != null && images.length + files.length < taskMaxImages)
          Pressable(
            onTap: busy ? null : onAdd,
            semanticLabel: l10n.taskAddImages,
            builder: (context, s) => Container(
              width: _tileWidth,
              height: _tileHeight,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: s.active ? c.surface2 : Colors.transparent,
                borderRadius: AppRadius.all(AppRadius.md),
                border: Border.all(color: s.active ? c.accent : c.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(AppIcons.image, size: 18, color: s.active ? c.accent : c.textMuted),
                  const SizedBox(height: 6),
                  Text(
                    l10n.taskAddImages,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: s.active ? c.accent : c.textMuted),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.child, this.onRemove});

  final Widget child;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.chatRemoveImage;
    return SizedBox(
      width: _tileWidth,
      height: _tileHeight,
      child: ClipRRect(
        borderRadius: AppRadius.all(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (onRemove != null)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: Pressable(
                  onTap: onRemove,
                  tooltip: label,
                  semanticLabel: label,
                  builder: (context, s) => SizedBox.square(
                    dimension: 44,
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: Container(
                        width: 28,
                        height: 28,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: s.active ? 0.8 : 0.55),
                          borderRadius: AppRadius.all(AppRadius.sm),
                        ),
                        child: const Center(child: AppIcon(AppIcons.x, size: 14, strokeWidth: 2, color: Colors.white)),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
