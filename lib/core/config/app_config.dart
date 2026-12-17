///   flutter run --dart-define=API_URL=http://localhost:8000
abstract final class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://api.portfly.me');
  static const siteUrl = String.fromEnvironment('SITE_URL', defaultValue: 'https://portfly.me');
  static const appcastUrl = String.fromEnvironment('APPCAST_URL');
  static const requestTimeout = Duration(seconds: 20);
  static const uploadTimeout = Duration(minutes: 3);
}
