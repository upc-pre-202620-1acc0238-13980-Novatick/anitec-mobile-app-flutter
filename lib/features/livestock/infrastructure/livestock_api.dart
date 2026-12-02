// ignore_for_file: use_null_aware_elements
import 'package:dio/dio.dart';

class LivestockApi {
  LivestockApi(this._dio);

  final Dio _dio;

  Options _auth(String bearer) => Options(headers: {'Authorization': bearer});

  Future<Response<dynamic>> observations(String bearer, String id) =>
      _dio.get<dynamic>('animals/$id/observations', options: _auth(bearer));

  Future<Response<dynamic>> addObservation(String bearer, String id, String text) =>
      _dio.post<dynamic>('animals/$id/observations', data: {'text': text}, options: _auth(bearer));

  Future<Response<dynamic>> updateAnimal(String bearer, String id, Map<String, dynamic> body) =>
      _dio.put<dynamic>('animals/$id', data: body, options: _auth(bearer));

  Future<Response<dynamic>> deactivateAnimal(String bearer, String id) =>
      _dio.delete<dynamic>('animals/$id', options: _auth(bearer));

  Future<Response<dynamic>> createAnimal(String bearer, Map<String, dynamic> body) =>
      _dio.post<dynamic>('animals', data: body, options: _auth(bearer));

  Future<Response<dynamic>> animal(String bearer, String id) =>
      _dio.get<dynamic>('animals/$id', options: _auth(bearer));

  Future<Response<dynamic>> farms(String bearer) =>
      _dio.get<dynamic>('farms', options: _auth(bearer));

  Future<Response<dynamic>> farm(String bearer, String id) =>
      _dio.get<dynamic>('farms/$id', options: _auth(bearer));

  Future<Response<dynamic>> createFarm(String bearer, Map<String, dynamic> body) =>
      _dio.post<dynamic>('farms', data: body, options: _auth(bearer));

  Future<Response<dynamic>> species(String bearer) =>
      _dio.get<dynamic>('species', options: _auth(bearer));

  Future<Response<dynamic>> inventory(
    String bearer, {
    String? search,
    String? speciesId,
    String? status,
    String? farmId,
  }) =>
      _dio.get<dynamic>(
        'animals',
        queryParameters: {
          if (search != null) 'search': search,
          if (speciesId != null) 'species': speciesId,
          if (status != null) 'status': status,
          if (farmId != null) 'farmId': farmId,
        },
        options: _auth(bearer),
      );

  Future<Response<dynamic>> farmAnimals(
    String bearer,
    String farmId, {
    String? search,
    String? speciesId,
    String? status,
  }) =>
      _dio.get<dynamic>(
        'farms/$farmId/animals',
        queryParameters: {
          if (search != null) 'search': search,
          if (speciesId != null) 'species': speciesId,
          if (status != null) 'status': status,
        },
        options: _auth(bearer),
      );

  Future<Response<dynamic>> capacity(String bearer) =>
      _dio.get<dynamic>('animals/capacity', options: _auth(bearer));
}
