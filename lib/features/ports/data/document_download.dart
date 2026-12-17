import 'dart:io';

import '../../../core/network/api_client.dart';

String safeFileName(String name) {
  final clean = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').trim();
  return clean.isEmpty ? 'file' : clean;
}

Future<String> downloadDocument({required ApiClient api, required String url, required String name}) async {
  final bytes = await api.bytes(url);
  final dir = await Directory.systemTemp.createTemp('portfly_');
  final file = File('${dir.path}${Platform.pathSeparator}${safeFileName(name)}');
  await file.writeAsBytes(bytes);
  return file.path;
}

String fileSizeText(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = value >= 10 || value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);
  return '$text ${units[unit]}';
}
