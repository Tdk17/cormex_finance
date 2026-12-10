class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  final String environment;
  final String apiBaseUrl;

  static const current = AppConfig(
    environment: String.fromEnvironment('APP_ENV', defaultValue: 'development'),
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8080/api',
    ),
  );
}
