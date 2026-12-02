import 'package:dio/dio.dart';

import '../../features/auth/domain/auth_repository.dart';

/// Infrastructure-only parsing of the shared `Envelope<T>` wire contract.
class Envelope {
  const Envelope({required this.body});

  final Map<dynamic, dynamic> body;

  bool get success => body['success'] == true;

  String? get message => body['message'] as String?;

  String? get timestamp => body['timestamp'] as String?;

  Object? get data => body['data'];
}

Envelope? parseEnvelope(Object? raw) {
  if (raw is! Map) return null;
  return Envelope(body: raw);
}

AuthProblem problemForStatus(int status) {
  if (status == 401) return AuthProblem.unauthorized;
  if (status == 403) return AuthProblem.forbidden;
  return AuthProblem.server;
}

AuthFailure failureFromResponse(Response<dynamic> response) {
  String? code;
  final fields = <MapEntry<String, String>>[];
  final body = response.data;
  if (body is Map) {
    code = body['errorCode'] as String?;
    final details = body['details'];
    if (details is List) {
      for (final item in details) {
        if (item is Map && item['field'] is String && item['error'] is String) {
          fields.add(MapEntry(item['field'] as String, item['error'] as String));
        }
      }
    }
  }
  return AuthFailure(
    problemForStatus(response.statusCode ?? 0),
    status: response.statusCode ?? 0,
    code: code,
    fields: fields,
  );
}

Never invalidResponse() => throw AuthFailure(AuthProblem.invalidResponse);

/// Validates `success`, `message` and `timestamp`, then returns `data`.
Envelope acceptedEnvelope(Response<dynamic> response, {int expected = 200}) {
  if (response.statusCode != expected) throw failureFromResponse(response);
  final envelope = parseEnvelope(response.data);
  if (envelope == null ||
      envelope.success != true ||
      envelope.message == null ||
      envelope.timestamp == null) {
    invalidResponse();
  }
  return envelope;
}

Map<dynamic, dynamic> envelopeMap(Response<dynamic> response, {int expected = 200}) {
  final data = acceptedEnvelope(response, expected: expected).data;
  if (data is! Map) invalidResponse();
  return data;
}

List<dynamic> envelopeList(Response<dynamic> response, {int expected = 200}) {
  final data = acceptedEnvelope(response, expected: expected).data;
  if (data is! List) invalidResponse();
  return data;
}
