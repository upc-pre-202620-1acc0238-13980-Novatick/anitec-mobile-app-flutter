import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const _academicUrl = 'https://anitec-staging.onrender.com/api/v1/';
  static const _developmentUrl = String.fromEnvironment(
    'ANITEC_DEV_API_BASE_URL',
    defaultValue: _academicUrl,
  );

  static String get apiBaseUrl =>
      kReleaseMode ? _academicUrl : validateDevelopmentUrl(_developmentUrl);

  static String validateDevelopmentUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.authority.contains('@') ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path != '/api/v1' && uri.path != '/api/v1/')) {
      throw const FormatException(
        'ANITEC_DEV_API_BASE_URL debe ser una URL HTTPS con la ruta /api/v1/.',
      );
    }
    return uri.replace(path: '/api/v1/').toString();
  }

  static const connectTimeout = Duration(seconds: 10);
  static const readTimeout = Duration(seconds: 35);
  static const sendTimeout = Duration(seconds: 45);
}
