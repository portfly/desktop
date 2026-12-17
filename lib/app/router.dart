import 'package:go_router/go_router.dart';

import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/forgot_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/messages/presentation/messages_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/ports/presentation/create_port_screen.dart';
import '../features/ports/presentation/port_screen.dart';
import '../features/ports/presentation/ports_screen.dart';
import '../features/settings/presentation/profile_settings_screen.dart';
import '../features/settings/presentation/security_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/storage_screen.dart';
import '../features/tasks/presentation/board_screen.dart';
import '../features/tasks/presentation/tasks_screen.dart';
import 'app_services.dart';
import 'shell/app_shell.dart';
import 'shell/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgot = '/forgot';
  static const ports = '/ports';
  static const newPort = '/ports/new';
  static const tasks = '/tasks';
  static const board = '/board';
  static const messages = '/messages';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const settingsSecurity = '/settings/security';
  static const settingsProfile = '/settings/profile';
  static const settingsStorage = '/settings/storage';

  static String port(String uid) => '/ports/$uid';
}

const _guest = {AppRoutes.login, AppRoutes.signup, AppRoutes.forgot};

GoRouter createRouter(AppServices services) {
  final auth = services.auth;
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      return switch (auth.status) {
        AuthStatus.restoring => location == AppRoutes.splash ? null : AppRoutes.splash,
        AuthStatus.signedOut => _guest.contains(location) ? null : AppRoutes.login,
        AuthStatus.signedIn => location == AppRoutes.splash || _guest.contains(location) ? AppRoutes.tasks : null,
      };
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup, builder: (_, _) => const SignupScreen()),
      GoRoute(path: AppRoutes.forgot, builder: (_, _) => const ForgotScreen()),
      GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: AppRoutes.settingsSecurity,
        builder: (_, state) => SecurityScreen(openPhone: state.uri.queryParameters['phone'] == '1'),
      ),
      GoRoute(path: AppRoutes.settingsProfile, builder: (_, _) => const ProfileSettingsScreen()),
      GoRoute(path: AppRoutes.settingsStorage, builder: (_, _) => const StorageScreen()),
      GoRoute(path: AppRoutes.newPort, builder: (_, _) => const CreatePortScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.tasks, builder: (_, _) => const TasksScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ports,
                builder: (_, _) => const PortsScreen(),
                routes: [
                  GoRoute(
                    path: ':uid',
                    builder: (_, state) => PortScreen(
                      uid: state.pathParameters['uid']!,
                      tab: state.uri.queryParameters['tab'],
                      issue: state.uri.queryParameters['task'] ?? state.uri.queryParameters['issue'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (_, state) => MessagesScreen(portUid: state.uri.queryParameters['port']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.board, builder: (_, _) => const BoardScreen())],
          ),
        ],
      ),
    ],
  );
}
