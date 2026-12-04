class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://moonlit-backend-3eng.onrender.com',
  );
}
