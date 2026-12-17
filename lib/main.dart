import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_services.dart';
import 'app/desktop_integration.dart';
import 'core/platform/app_updater.dart';
import 'core/platform/autostart.dart';
import 'core/storage/key_value_store.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final hidden = args.contains(kHiddenArgument);
  final services = AppServices.create(storage: await PrefsKeyValueStore.create());
  services.auth.restore();
  services.followLiveUpdates();
  await services.initWindow(hidden: hidden);
  final desktop = services.desktop = DesktopIntegration(services);
  runApp(
    PortflyApp(
      services: services,
      onRouter: (router) => desktop.start(router, hidden: hidden),
    ),
  );
  AppUpdater.init();
  services.updates.start();
}
