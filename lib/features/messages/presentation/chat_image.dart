import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../../l10n/l10n.dart';
import 'chat_format.dart';

class ChatImage extends StatelessWidget {
  const ChatImage({super.key, required this.path, required this.title, this.width, this.height, this.maxWidth = 280});

  final String path;
  final String title;
  final int? width;
  final int? height;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final url = absoluteUrl(path);
    final ratio = width != null && height != null && width! > 0 && height! > 0 ? width! / height! : 4 / 3;
    final w = width == null ? maxWidth : (width!.toDouble() < maxWidth ? width!.toDouble() : maxWidth);
    return Pressable(
      onTap: () => showImageViewer(context, path, title),
      semanticLabel: title,
      builder: (context, s) => ClipRRect(
        borderRadius: AppRadius.all(AppRadius.md),
        child: SizedBox(
          width: w < 120 ? 120 : w,
          child: AspectRatio(
            aspectRatio: ratio,
            child: CachedNetworkImage(
              imageUrl: url,
              cacheKey: url,
              httpHeaders: authHeaders(context),
              fit: BoxFit.cover,
              placeholder: (_, _) => ColoredBox(color: c.surface3),
              errorWidget: (_, _, _) => ColoredBox(color: c.surface3),
            ),
          ),
        ),
      ),
    );
  }
}

const _doubleTapScale = 2.5;

/// Rasm butun ekranda: chimdib yoki ikki marta bosib kattalashtiriladi, Esc yoki yopish tugmasi bilan yopiladi.
Future<void> showImageViewer(BuildContext context, String path, String title) {
  final url = absoluteUrl(path);
  final headers = authHeaders(context);
  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: AppDurations.medium,
      reverseTransitionDuration: AppDurations.fast,
      pageBuilder: (_, _, _) => _ImageViewer(url: url, headers: headers, title: title),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _ImageViewer extends StatefulWidget {
  const _ImageViewer({required this.url, required this.headers, required this.title});

  final String url;
  final Map<String, String> headers;
  final String title;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  final _transform = TransformationController();
  Offset _tap = Offset.zero;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    if (_transform.value != Matrix4.identity()) {
      _transform.value = Matrix4.identity();
      return;
    }
    _transform.value = Matrix4.identity()
      ..translateByDouble(-_tap.dx * (_doubleTapScale - 1), -_tap.dy * (_doubleTapScale - 1), 0, 1)
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Colors.black,
      body: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop()},
        child: Focus(
          autofocus: true,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onDoubleTapDown: (details) => _tap = details.localPosition,
                onDoubleTap: _toggleZoom,
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: 1,
                  maxScale: 6,
                  child: SizedBox.expand(
                    child: CachedNetworkImage(
                      imageUrl: widget.url,
                      cacheKey: widget.url,
                      httpHeaders: widget.headers,
                      fit: BoxFit.contain,
                      placeholder: (_, _) => const Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.white)),
                      errorWidget: (_, _, _) => Center(
                        child: Text(l10n.chatImageFailed, style: AppText.body.copyWith(color: AppColors.white)),
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                top: 0,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x99000000), Color(0x00000000)]),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppIconButton(icon: AppIcons.x, label: l10n.close, color: AppColors.white, onPressed: () => Navigator.of(context).pop()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
