import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_services.dart';
import 'core/platform/app_updater.dart';
import 'core/storage/key_value_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = AppServices.create(storage: await PrefsKeyValueStore.create());
  services.auth.restore();
  services.followLiveUpdates();
  await services.initWindow();
  runApp(PortflyApp(services: services));
  AppUpdater.init();
}
