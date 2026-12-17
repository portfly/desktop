import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../format/formatters.dart';
import '../theme/app_tokens.dart';
import 'system_notifier.dart';

const _cardWidth = 340.0;
const _padding = 14.0;
const _avatar = 44.0;
const _gap = 12.0;
const _closeSize = 24.0;
const _closeCross = 4.0;
const _titleLines = 1;
const _bodyLines = 3;
const _photoLimit = Duration(seconds: 2);

/// Soya uchun karta atrofida qoldiriladigan joy.
const popupInset = 16.0;

typedef PopupImage = ({int width, int height, Rect card, Rect close, Uint8List pixels});

/// Burchakdagi oynacha rasmi: ilova oynasi yashirin bo'lsa ham chiziladi. O'lchamlar [scale] ga ko'paytirilgan pikselda.
Future<PopupImage> paintPopup({required String title, required String body, required NoteFace? face, required PopupStyle style, required double scale}) async {
  final (:colors, :direction) = style;
  final rtl = direction == TextDirection.rtl;
  const textWidth = _cardWidth - _padding * 2 - _avatar - _gap;
  final heading = _text(title, AppText.body.copyWith(fontWeight: FontWeight.w700, color: colors.textStrong), _titleLines, textWidth - _closeSize, direction);
  final content = _text(body, AppText.caption.copyWith(color: colors.textSecondary), _bodyLines, textWidth, direction);
  final textHeight = heading.height + (body.isEmpty ? 0 : 3 + content.height);
  final height = _padding * 2 + (textHeight > _avatar ? textHeight : _avatar);
  final size = Size(_cardWidth + popupInset * 2, height + popupInset * 2);
  final card = Rect.fromLTWH(popupInset, popupInset, _cardWidth, height);
  final width = (size.width * scale).ceil();
  final pixelHeight = (size.height * scale).ceil();

  final photo = await _photo(face?.photo);
  final logo = face == null ? await vg.loadPicture(const SvgAssetLoader('assets/brand/portfly.svg'), null) : null;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  final shape = RRect.fromRectAndRadius(card, const Radius.circular(AppRadius.xl));
  canvas
    ..drawRRect(
      shape.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    )
    ..drawRRect(shape, Paint()..color = colors.surface)
    ..drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = colors.border,
    );

  final avatarLeft = rtl ? card.right - _padding - _avatar : card.left + _padding;
  final avatar = Rect.fromLTWH(avatarLeft, card.top + _padding, _avatar, _avatar);
  if (photo != null) {
    canvas
      ..save()
      ..clipPath(Path()..addOval(avatar));
    paintImage(canvas: canvas, rect: avatar, image: photo, fit: BoxFit.cover, filterQuality: FilterQuality.medium);
    canvas.restore();
  } else if (logo != null) {
    canvas
      ..save()
      ..translate(avatar.left, avatar.top)
      ..scale(_avatar / logo.size.width)
      ..drawPicture(logo.picture)
      ..restore();
  } else {
    final name = face!.name;
    canvas.drawOval(avatar, Paint()..color = colors.surface4);
    final letters = _text(
      initialsOf(name),
      AppText.body.copyWith(fontSize: _avatar * 0.38, fontWeight: FontWeight.w700, color: colors.toneOf(name), height: 1),
      1,
      _avatar,
      TextDirection.ltr,
    );
    letters.paint(canvas, avatar.center - Offset(letters.width / 2, letters.height / 2));
  }

  final top = card.top + (height - textHeight) / 2;
  final textLeft = card.left + _padding + (rtl ? 0 : _avatar + _gap);
  heading.paint(canvas, Offset(rtl ? textLeft + textWidth - heading.width : textLeft, top));
  if (body.isNotEmpty) content.paint(canvas, Offset(rtl ? textLeft + textWidth - content.width : textLeft, top + heading.height + 3));

  final close = Rect.fromLTWH(rtl ? card.left + 6 : card.right - _closeSize - 6, card.top + 6, _closeSize, _closeSize);
  final cross = Paint()
    ..color = colors.textMuted
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;
  canvas
    ..drawLine(close.center + const Offset(-_closeCross, -_closeCross), close.center + const Offset(_closeCross, _closeCross), cross)
    ..drawLine(close.center + const Offset(-_closeCross, _closeCross), close.center + const Offset(_closeCross, -_closeCross), cross);

  final picture = recorder.endRecording();
  final image = await picture.toImage(width, pixelHeight);
  final data = await image.toByteData();
  picture.dispose();
  image.dispose();
  logo?.picture.dispose();
  heading.dispose();
  content.dispose();
  Rect pixels(Rect r) => Rect.fromLTRB(r.left * scale, r.top * scale, r.right * scale, r.bottom * scale);
  return (width: width, height: pixelHeight, card: pixels(card), close: pixels(close), pixels: data!.buffer.asUint8List());
}

TextPainter _text(String text, TextStyle style, int lines, double width, TextDirection direction) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: direction,
  maxLines: lines,
  ellipsis: '…',
)..layout(maxWidth: width);

Future<ui.Image?> _photo(String? url) async {
  if (url == null || url.isEmpty) return null;
  final result = Completer<ui.Image?>();
  final stream = CachedNetworkImageProvider(url).resolve(ImageConfiguration.empty);
  final listener = ImageStreamListener(
    (info, _) => result.isCompleted ? info.dispose() : result.complete(info.image),
    onError: (_, _) => result.isCompleted ? null : result.complete(null),
  );
  stream.addListener(listener);
  try {
    return await result.future.timeout(_photoLimit, onTimeout: () => null);
  } finally {
    stream.removeListener(listener);
  }
}
