import '../../../app/router.dart';

const _shellTabs = {AppRoutes.ports, AppRoutes.tasks, AppRoutes.messages, AppRoutes.notifications};

String? routeForNotificationUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.path.isEmpty) return null;
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return null;
  final query = uri.queryParameters;
  switch (segments.first) {
    case 'dashboard' || 'tasks':
      return AppRoutes.tasks;
    case 'notifications':
      return AppRoutes.notifications;
    case 'settings':
      return switch (segments.length > 1 ? segments[1] : '') {
        'security' => AppRoutes.settingsSecurity,
        'profile' => AppRoutes.settingsProfile,
        'storage' => AppRoutes.settingsStorage,
        _ => AppRoutes.settings,
      };
    case 'ports':
      if (segments.length < 2) return AppRoutes.ports;
      final extra = {...query};
      if (segments.length > 2) extra['tab'] = segments[2];
      final base = AppRoutes.port(segments[1]);
      return extra.isEmpty ? base : Uri(path: base, queryParameters: extra).toString();
    case 'messages':
      final port = query['port'];
      return port == null || port.isEmpty ? AppRoutes.messages : chatRoute(port);
    default:
      return null;
  }
}

String chatRoute(String portUid) => Uri(path: AppRoutes.messages, queryParameters: {'port': portUid}).toString();

bool isShellTabRoute(String route) => _shellTabs.contains(Uri.parse(route).path);
