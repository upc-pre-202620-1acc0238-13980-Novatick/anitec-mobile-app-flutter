// ignore_for_file: use_null_aware_elements
import 'package:dio/dio.dart';

class LinkingApi {
  LinkingApi(this._dio);

  final Dio _dio;

  Options _auth(String bearer) => Options(headers: {'Authorization': bearer});

  Future<Response<dynamic>> recentCare(String bearer, int page, int size) => _dio.get<dynamic>(
        'attentions/recent-care',
        queryParameters: {'page': page, 'size': size},
        options: _auth(bearer),
      );

  Future<Response<dynamic>> createCare(String bearer, Map<String, dynamic> body) =>
      _dio.post<dynamic>('attentions', data: body, options: _auth(bearer));

  Future<Response<dynamic>> medicalHistory(String bearer, String animalId) =>
      _dio.get<dynamic>('animals/$animalId/medical-history', options: _auth(bearer));

  Future<Response<dynamic>> care(String bearer, String id) =>
      _dio.get<dynamic>('attentions/$id', options: _auth(bearer));

  Future<Response<dynamic>> editCare(String bearer, String id, Map<String, dynamic> body) =>
      _dio.put<dynamic>('attentions/$id', data: body, options: _auth(bearer));

  Future<Response<dynamic>> careItems(String bearer, String id) =>
      _dio.get<dynamic>('attentions/$id/care-items', options: _auth(bearer));

  Future<Response<dynamic>> addCareItem(String bearer, String id, Map<String, dynamic> body) =>
      _dio.post<dynamic>('attentions/$id/care-items', data: body, options: _auth(bearer));

  Future<Response<dynamic>> addTreatment(String bearer, String id, Map<String, dynamic> body) =>
      _dio.post<dynamic>('attentions/$id/treatments', data: body, options: _auth(bearer));

  Future<Response<dynamic>> addVaccination(String bearer, String id, Map<String, dynamic> body) =>
      _dio.post<dynamic>('attentions/$id/vaccinations', data: body, options: _auth(bearer));

  Future<Response<dynamic>> saveInstructions(String bearer, String id, String content, {required bool editing}) =>
      _dio.request<dynamic>(
        'attentions/$id/instructions',
        data: {'content': content},
        options: Options(method: editing ? 'PUT' : 'POST', headers: {'Authorization': bearer}),
      );

  Future<Response<dynamic>> scheduleFollowUp(String bearer, Map<String, dynamic> body) =>
      _dio.post<dynamic>('visits/follow-up', data: body, options: _auth(bearer));
  Future<Response<dynamic>> upcomingVisits(String bearer) =>
      _dio.get<dynamic>('visits/upcoming', options: _auth(bearer));

  Future<Response<dynamic>> scheduleVisit(String bearer, Map<String, dynamic> body) =>
      _dio.post<dynamic>('visits/schedule', data: body, options: _auth(bearer));

  Future<Response<dynamic>> rescheduleVisit(String bearer, String id, Map<String, dynamic> body) =>
      _dio.patch<dynamic>('visits/$id/schedule', data: body, options: _auth(bearer));

  Future<Response<dynamic>> visits(String bearer, String from, String to) => _dio.get<dynamic>(
        'visits',
        queryParameters: {'from': from, 'to': to},
        options: _auth(bearer),
      );

  Future<Response<dynamic>> links(String bearer) => _dio.get<dynamic>('vet-links', options: _auth(bearer));

  Future<Response<dynamic>> invite(String bearer, String language, Map<String, dynamic> body) =>
      _dio.post<dynamic>(
        'invitations',
        data: body,
        options: Options(headers: {'Authorization': bearer, 'Accept-Language': language}),
      );

  Future<Response<dynamic>> pending(String bearer) =>
      _dio.get<dynamic>('invitations/pending', options: _auth(bearer));

  Future<Response<dynamic>> respond(String bearer, String id, Map<String, dynamic> body) =>
      _dio.put<dynamic>('invitations/$id/respond', data: body, options: _auth(bearer));

  Future<Response<dynamic>> farmers(String bearer) =>
      _dio.get<dynamic>('vet-links/my-farmers', options: _auth(bearer));

  Future<Response<dynamic>> capacity(String bearer) =>
      _dio.get<dynamic>('vet-links/capacity', options: _auth(bearer));

  Future<Response<dynamic>> revoke(String bearer, String id) =>
      _dio.delete<dynamic>('vet-links/$id', options: _auth(bearer));
}
