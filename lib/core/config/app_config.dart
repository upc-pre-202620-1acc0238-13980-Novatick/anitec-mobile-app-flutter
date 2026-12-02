/// Build configuration mirrored from the Kotlin `alpha`/`release` variants.
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = 'https://anitec-staging.onrender.com/api/v1/';
  static const String apiEnvironment = 'ACADEMIC';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration readTimeout = Duration(seconds: 35);
  static const Duration callTimeout = Duration(seconds: 45);

  /// Render Free may cold-start after 15 idle minutes.
  static const Duration restoreTimeout = Duration(seconds: 45);
}
