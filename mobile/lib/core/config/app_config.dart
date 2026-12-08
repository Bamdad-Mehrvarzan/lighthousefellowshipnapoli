enum AppEnvironment { dev, prod }

final class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.fcmTopicPrefix,
    required this.enableHttpLogging,
  });

  final AppEnvironment environment;
  final String apiBaseUrl;
  final String fcmTopicPrefix;
  final bool enableHttpLogging;

  bool get isDev => environment == AppEnvironment.dev;
  bool get isProd => environment == AppEnvironment.prod;

  static AppConfig fromEnvironment() {
    const rawEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const rawBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8008',
    );
    const rawTopicPrefix = String.fromEnvironment(
      'FCM_TOPIC_PREFIX',
      defaultValue: 'announcements_dev',
    );
    const enableLogging = bool.fromEnvironment(
      'ENABLE_HTTP_LOGGING',
      defaultValue: rawEnv != 'prod',
    );

    final sanitizedBaseUrl = rawBaseUrl.endsWith('/')
        ? rawBaseUrl.substring(0, rawBaseUrl.length - 1)
        : rawBaseUrl;

    return AppConfig(
      environment: rawEnv == 'prod' ? AppEnvironment.prod : AppEnvironment.dev,
      apiBaseUrl: sanitizedBaseUrl,
      fcmTopicPrefix: rawTopicPrefix,
      enableHttpLogging: enableLogging,
    );
  }
}