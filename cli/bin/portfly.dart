import 'dart:io';

import 'package:portfly_cli/portfly_cli.dart';
import 'package:portfly_cli/src/term.dart';

Future<void> main(List<String> args) async {
  final restore = useUtf8Console();
  try {
    exitCode = await run(args);
  } finally {
    restore();
    await Future.wait([stdout.flush(), stderr.flush()]);
  }
}
