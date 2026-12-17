import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file/memory.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

final onePixelPng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

class FakeImages extends Fake implements BaseCacheManager {
  FakeImages(this.bytes);

  final Uint8List bytes;

  @override
  Stream<FileResponse> getFileStream(String url, {String? key, Map<String, String>? headers, bool withProgress = false}) {
    final file = MemoryFileSystem().file('image.png')..writeAsBytesSync(bytes);
    return Stream.value(FileInfo(file, FileSource.Online, DateTime(2030), url));
  }
}

void useFakeImages([Uint8List? bytes]) => CachedNetworkImageProvider.defaultCacheManager = FakeImages(bytes ?? onePixelPng);
