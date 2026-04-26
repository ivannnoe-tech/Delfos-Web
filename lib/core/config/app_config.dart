class AppConfig {
  const AppConfig._();

  static const appName = 'Delfos Analytics';

  static const apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3001',
  );

  static const apiHealthPath = String.fromEnvironment(
    'API_HEALTH_PATH',
    defaultValue: '/health',
  );

  static const apiTimeout = Duration(seconds: 20);
}
