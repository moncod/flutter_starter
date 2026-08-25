enum AppEnvironment { development, staging, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
  });

  factory AppConfig.fromEnvironment() {
    const value = String.fromEnvironment('ENV', defaultValue: 'development');
    const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    final environment = AppEnvironment.values.firstWhere(
      (item) => item.name == value,
      orElse: () => AppEnvironment.development,
    );
    return AppConfig(
      environment: environment,
      appName: 'Flutter Starter',
      apiBaseUrl: baseUrl,
    );
  }

  final AppEnvironment environment;
  final String appName;
  final String apiBaseUrl;
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Laravel API version root. [apiBaseUrl] must be the server origin, without
  /// `/api/v1`, so environments can be swapped without changing API calls.
  String get apiV1BaseUrl {
    final origin = apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return origin.isEmpty ? '' : '$origin/api/v1';
  }

  bool get isProduction => environment == AppEnvironment.production;
}
