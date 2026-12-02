import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Mirrors the OkHttp configuration of `AuthContainer`.
class ApiClient {
  ApiClient({Dio? dio})
      : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.readTimeout,
                sendTimeout: AppConfig.sendTimeout,
                followRedirects: false,
                validateStatus: (_) => true,
                headers: const {'Accept': 'application/json'},
              ),
            ) {
    this.dio.interceptors.add(ReadEofRecovery(this.dio));
  }

  final Dio dio;
}

/// Recovers one header EOF on a read, like `ReadEofRecovery.kt`.
/// Only GETs are retried, and only once, so mutations are never repeated.
class ReadEofRecovery extends Interceptor {
  ReadEofRecovery(this._dio);

  final Dio _dio;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final message = err.message?.toLowerCase() ?? '';
    final attempt = (request.extra['eofAttempt'] as int?) ?? 0;
    final recoverable = request.method == 'GET' &&
        attempt == 0 &&
        err.type == DioExceptionType.connectionError &&
        (message.contains('unexpected end of stream') ||
            message.contains('connection closed') ||
            message.contains('eof') ||
            message.contains('reset'));
    if (!recoverable) return handler.next(err);
    try {
      final response = await _dio.fetch<dynamic>(
        request.copyWith(extra: {...request.extra, 'eofAttempt': 1}),
      );
      handler.resolve(response);
    } catch (_) {
      handler.next(err);
    }
  }
}
