/// الدور الذي يعمل به التطبيق: راكب أو سائق.
enum AppRole { rider, driver }

/// إعدادات التشغيل الأساسية.
class AppConfig {
  const AppConfig({required this.role, required this.apiBaseUrl});

  final AppRole role;
  final String apiBaseUrl;

  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/v1',
  );

  static AppConfig forRole(AppRole role) =>
      AppConfig(role: role, apiBaseUrl: _envBaseUrl);
}
