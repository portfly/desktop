import 'dart:io';

import 'package:portfly_vault/portfly_vault.dart';

Future<void> main(List<String> args) async {
  final vault = SecretServiceVault(fallback: PrivateFileVault(File('${args.first}/session.json')));
  await vault.write('via-file');
  if (await vault.read() != 'via-file') exit(1);
}
