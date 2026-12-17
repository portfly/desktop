import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/app/router.dart';
import 'package:portfly_app/features/notifications/application/notification_routes.dart';

void main() {
  group('routeForNotificationUrl', () {
    test('maps tab pages', () {
      expect(routeForNotificationUrl('/dashboard'), AppRoutes.tasks);
      expect(routeForNotificationUrl('/tasks'), AppRoutes.tasks);
      expect(routeForNotificationUrl('/notifications'), AppRoutes.notifications);
    });

    test('maps settings pages, also given as a full site link', () {
      expect(routeForNotificationUrl('https://portfly.me/settings/security'), AppRoutes.settingsSecurity);
      expect(routeForNotificationUrl('/settings/profile'), AppRoutes.settingsProfile);
      expect(routeForNotificationUrl('/settings'), AppRoutes.settings);
    });

    test('maps ports and their tabs', () {
      expect(routeForNotificationUrl('/ports/abc123'), '/ports/abc123');
      expect(routeForNotificationUrl('/ports/abc123/tasks'), '/ports/abc123?tab=tasks');
      expect(routeForNotificationUrl('/ports/abc123/hiring'), '/ports/abc123?tab=hiring');
      expect(routeForNotificationUrl('/ports/abc123/tasks?task=TPG'), '/ports/abc123?task=TPG&tab=tasks');
      expect(routeForNotificationUrl('/ports/abc123/tasks?issue=TPG'), '/ports/abc123?issue=TPG&tab=tasks');
      expect(routeForNotificationUrl('/ports/abc123?offer=1'), '/ports/abc123?offer=1');
      expect(routeForNotificationUrl('/ports'), AppRoutes.ports);
    });

    test('maps chat with the port query', () {
      expect(routeForNotificationUrl('/messages?port=xyz'), '/messages?port=xyz');
      expect(routeForNotificationUrl('/messages'), AppRoutes.messages);
    });

    test('stays put for pages the app does not have', () {
      for (final url in ['/explore', '/earnings', '/portfolio', '/portfolio/reviews', '/u/ali', '/@ali']) {
        expect(routeForNotificationUrl(url), isNull);
      }
    });

    test('ignores unknown or empty urls', () {
      expect(routeForNotificationUrl(''), isNull);
      expect(routeForNotificationUrl('/'), isNull);
      expect(routeForNotificationUrl('/help/faq'), isNull);
    });

    test('shell tabs are recognised with their query', () {
      expect(isShellTabRoute(AppRoutes.ports), isTrue);
      expect(isShellTabRoute(AppRoutes.notifications), isTrue);
      expect(isShellTabRoute('/messages?port=xyz'), isTrue);
      expect(isShellTabRoute('/ports/abc'), isFalse);
    });
  });
}
