import 'package:dio/dio.dart';

/// Infrastructure-only port; credentials never reach presentation.
///
/// Runs the request with a valid bearer token, refreshing it when needed, and
/// returns the validated `data` member of the response envelope.
abstract class AuthorizedRequests {
  Future<Object?> execute(
    Future<Response<dynamic>> Function(String bearer) request, {
    int expected = 200,
  });
}
