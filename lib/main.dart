import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_services.dart';
import 'app/desktop_integration.dart';
import 'core/platform/app_updater.dart';
import 'core/platform/autostart.dart';
import 'core/storage/key_value_store.dart';
import 'features/tasks/application/timer_panel_state.dart';
import 'features/tasks/presentation/timer_panel_app.dart';

Future<void> main(List<String> args) async {
  if (args.contains(timerPanelArgument)) return runTimerPanel();
  WidgetsFlutterBinding.ensureInitialized();
  final hidden = args.contains(kHiddenArgument);
  final storage = await PrefsKeyValueStore.create();
  final services = AppServices.create(storage: storage);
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
  const Autostart().setUp(storage);
  services.updates.start();
  services.installer.cleanUp();
}
