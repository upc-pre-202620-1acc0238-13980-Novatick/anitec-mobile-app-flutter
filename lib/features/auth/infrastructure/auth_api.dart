import 'package:dio/dio.dart';

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<Response<dynamic>> register(Map<String, dynamic> body, String language) => _dio.post<dynamic>(
        'auth/register',
        data: body,
        options: Options(headers: {'Accept-Language': language}),
      );

  Future<Response<dynamic>> verify(Map<String, dynamic> body) => _dio.post<dynamic>('auth/verify', data: body);

  Future<Response<dynamic>> resend(Map<String, dynamic> body, String language) => _dio.post<dynamic>(
        'auth/resend-code',
        data: body,
        options: Options(headers: {'Accept-Language': language}),
      );

  Future<Response<dynamic>> login(Map<String, dynamic> body) => _dio.post<dynamic>('auth/login', data: body);

  Future<Response<dynamic>> refresh(Map<String, dynamic> body) =>
      _dio.post<dynamic>('auth/refresh-token', data: body);

  Future<Response<dynamic>> logout(Map<String, dynamic> body) => _dio.post<dynamic>('auth/logout', data: body);

  Future<Response<dynamic>> me(String bearer) => _dio.get<dynamic>(
        'account/me',
        options: Options(headers: {'Authorization': bearer}),
      );
}
