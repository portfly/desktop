import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_menu.dart';
import '../l10n/l10n.dart';
import 'app_services.dart';
import 'app_settings.dart';
import 'router.dart';
import 'shell/window_caption.dart';

class PortflyApp extends StatefulWidget {
  const PortflyApp({super.key, required this.services, this.onRouter});

  final AppServices services;
  final ValueChanged<GoRouter>? onRouter;

  @override
  State<PortflyApp> createState() => _PortflyAppState();
}

class _PortflyAppState extends State<PortflyApp> {
  late final GoRouter _router = createRouter(widget.services);

  @override
  void initState() {
    super.initState();
    widget.onRouter?.call(_router);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.services.settings;
    return AppServicesScope(
      services: widget.services,
      child: AppSettingsScope(
        settings: settings,
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => MaterialApp.router(
            title: 'Portfly',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
            builder: (context, child) => PointerTracker(
              child: WindowResizeFrame(
                child: widget.services.window.supported
                    ? CallbackShortcuts(bindings: {const SingleActivator(LogicalKeyboardKey.f11): settings.toggleFullscreen}, child: child!)
                    : child!,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
