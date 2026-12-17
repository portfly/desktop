import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:pasteboard/pasteboard.dart';

import '../../../core/network/api_client.dart';
import '../../ports/data/document_download.dart';
import '../data/message_models.dart';

const _imageExtensions = {'png', 'jpg', 'jpeg', 'webp', 'gif'};

XTypeGroup imageTypeGroup(String label) => XTypeGroup(
  label: label,
  extensions: _imageExtensions.toList(),
  mimeTypes: const ['image/png', 'image/jpeg', 'image/webp', 'image/gif'],
  uniformTypeIdentifiers: const ['public.image'],
);

bool isImagePath(String path) => _imageExtensions.contains(path.split('.').last.toLowerCase());

Future<Uint8List> _toPng(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  return data!.buffer.asUint8List();
}

Future<String> _tempFile(Uint8List bytes, String name) async {
  final dir = await Directory.systemTemp.createTemp('portfly_');
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsBytes(bytes);
  return file.path;
}

/// Linux'da plagin rasmni bevosita yozmaydi, shuning uchun u fayl sifatida beriladi.
Future<bool> copyImage(ApiClient api, String path) async {
  try {
    final png = await _toPng(await api.bytes(path));
    if (Platform.isLinux) return await Pasteboard.writeFiles([await _tempFile(png, 'image.png')]);
    await Pasteboard.writeImage(png);
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> copyDocument(ApiClient api, MentionedDocument document) async {
  try {
    final path = await downloadDocument(api: api, url: '/ports/documents/${document.id}/download/', name: document.name);
    return await Pasteboard.writeFiles([path]);
  } catch (_) {
    return false;
  }
}

class ClipboardContent {
  const ClipboardContent({this.images = const [], this.files = const [], this.isBitmap = false});

  final List<String> images;
  final List<String> files;

  /// Fayl emas, nusxalangan rasmning o'zi (skrinshot). Word va Excel matn bilan birga shunday rasm ham qo'yadi.
  final bool isBitmap;

  String? get imagePath => images.firstOrNull;
  bool get isEmpty => images.isEmpty && files.isEmpty;
}

Future<ClipboardContent> readClipboard() async {
  try {
    final files = await Pasteboard.files();
    if (files.isNotEmpty) {
      return ClipboardContent(
        images: files.where(isImagePath).toList(),
        files: [
          for (final file in files)
            if (!isImagePath(file)) file,
        ],
      );
    }
    final image = await Pasteboard.image;
    if (image == null) return const ClipboardContent();
    return ClipboardContent(images: [await _tempFile(image, 'pasted.png')], isBitmap: true);
  } catch (_) {
    return const ClipboardContent();
  }
}
