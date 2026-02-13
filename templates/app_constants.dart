class AppConstants {
  AppConstants._();

  static const String appName = 'PROJECT_NAME';
  static const String appVersion = '1.0.0';

  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language_code';

  static const String secureTokenKey = 'secure_access_token';
  static const String secureRefreshTokenKey = 'secure_refresh_token';

  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration shortTimeout = Duration(seconds: 10);
  static const Duration longTimeout = Duration(minutes: 2);

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}
