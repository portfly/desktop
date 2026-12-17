import 'dart:io';

import 'package:flutter/foundation.dart';

String? _agent;

String? clientAgent() {
  if (kIsWeb) return null;
  return _agent ??= 'Mozilla/5.0 (${_system()}) Portfly/1';
}

String _system() => switch (defaultTargetPlatform) {
  TargetPlatform.macOS => 'Macintosh; Intel Mac OS X',
  TargetPlatform.windows => 'Windows NT 10.0; Win64; x64',
  TargetPlatform.linux => _linux(),
  _ => 'Unknown',
};

String _linux() {
  try {
    for (final line in File('/etc/os-release').readAsLinesSync()) {
      if (line.startsWith('NAME=')) {
        final name = line.substring(5).replaceAll('"', '').split(' ').first;
        if (name.isNotEmpty && name != 'Linux') return 'X11; $name; Linux x86_64';
      }
    }
  } catch (_) {}
  return 'X11; Linux x86_64';
}
