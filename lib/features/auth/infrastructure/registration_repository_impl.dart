import 'dart:io';

import 'package:dio/dio.dart';

import '../domain/registration_repository.dart';
import 'auth_api.dart';

class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl(this._api, {int Function()? now}) : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AuthApi _api;
  final int Function() _now;

  Never _invalid() => throw RegistrationFailure(code: 'INVALID_RESPONSE');

  String _language(String value) => value == 'en' ? 'en' : 'es';

  static const List<String> _fieldNames = ['name', 'lastName', 'email', 'password', 'role', 'code'];

  int? _instant(Object? raw) {
    if (raw is! String) return null;
    final match = RegExp(r'^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})(?:\.(\d{1,9}))?Z$').firstMatch(raw);
    if (match == null) return null;
    final fraction = (match.group(2) ?? '').padRight(3, '0').substring(0, 3);
    final parsed = DateTime.tryParse('${match.group(1)}.${fraction}Z');
    return parsed?.millisecondsSinceEpoch;
  }

  Map<dynamic, dynamic> _envelope(Response<dynamic> response, int expected) {
    if (response.statusCode != expected) {
      final body = response.data is Map ? response.data as Map : const {};
      final details = body['details'];
      final fields = <String>[];
      int? retryFromDetails;
      if (details is List) {
        for (final item in details) {
          if (item is! Map) continue;
          final field = item['field'];
          if (field is String && _fieldNames.contains(field)) fields.add(field);
          if (field == 'retryAt' && item['error'] is String) {
            final parsed = _instant(item['error']);
            if (parsed != null && (retryFromDetails == null || parsed > retryFromDetails)) {
              retryFromDetails = parsed;
            }
          }
        }
      }
      final retryHeader = int.tryParse(response.headers.value('Retry-After') ?? '');
      final fromHeader = retryHeader != null && retryHeader >= 0 && retryHeader <= 31536000
          ? _now() + retryHeader * 1000
          : null;
      final candidates = [fromHeader, retryFromDetails].whereType<int>();
      throw RegistrationFailure(
        status: response.statusCode ?? 0,
        code: body['errorCode'] as String?,
        fields: fields,
        retryAt: candidates.isEmpty ? null : candidates.reduce((a, b) => a > b ? a : b),
      );
    }
    final body = response.data;
    if (body is! Map || body['success'] != true || body['message'] == null || body['timestamp'] == null) {
      _invalid();
    }
    return body;
  }

  Map<dynamic, dynamic> _data(Map<dynamic, dynamic> envelope) {
    final data = envelope['data'];
    if (data is! Map) _invalid();
    return data;
  }

  Future<T> _safe<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on RegistrationFailure {
      rethrow;
    } on DioException catch (error) {
      if (error.type == DioExceptionType.unknown || error.error is SocketException) {
        throw RegistrationFailure(code: 'NETWORK_UNCERTAIN');
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        throw RegistrationFailure(code: 'NETWORK_UNCERTAIN');
      }
      throw RegistrationFailure(code: 'INVALID_RESPONSE');
    } on FormatException {
      throw RegistrationFailure(code: 'INVALID_RESPONSE');
    } catch (_) {
      throw RegistrationFailure(code: 'INVALID_RESPONSE');
    }
  }

  @override
  Future<RegistrationResult> register(RegistrationForm form, String language) => _safe(() async {
        RegistrationValidation.validate(form);
        final envelope = _envelope(
          await _api.register({
            'name': form.name.trim(),
            'lastName': form.lastName.trim(),
            'email': form.email.trim(),
            'password': form.password,
            'role': form.role.name,
          }, _language(language)),
          201,
        );
        final data = _data(envelope);
        final accountId = data['accountId'];
        final email = data['email'];
        if (accountId is! String || email is! String) _invalid();
        if (RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
                .firstMatch(accountId) ==
            null) {
          _invalid();
        }
        if (!RegistrationValidation.email(email) ||
            email.toLowerCase() != form.email.trim().toLowerCase() ||
            data['emailDelivery'] != 'UNCONFIRMED') {
          _invalid();
        }
        return RegistrationResult(accountId, email);
      });

  @override
  Future<void> verify(String email, String code, String? password) => _safe(() async {
        if (!RegistrationValidation.email(email) || !RegistrationValidation.otp(code)) {
          throw RegistrationFailure(issue: RegistrationIssue.otp);
        }
        if (password != null && password.length > 256) {
          throw RegistrationFailure(issue: RegistrationIssue.context);
        }
        _envelope(
          await _api.verify({'email': email, 'code': code, 'password': password}),
          200,
        );
      });

  @override
  Future<ResendResult> resend(String email, String? password, String language) => _safe(() async {
        if (!RegistrationValidation.email(email) || (password != null && password.length > 256)) {
          throw RegistrationFailure(issue: RegistrationIssue.context);
        }
        final envelope = _envelope(
          await _api.resend({'email': email, 'password': password}, _language(language)),
          202,
        );
        final data = envelope['data'];
        if (data == null) return const ResendResult(authorized: false);
        if (data is! Map) _invalid();
        final body = data;
        final remaining = body['remainingResends'];
        final next = _instant(body['nextResendAt']);
        if (body['email'] is! String ||
            (body['email'] as String).toLowerCase() != email.toLowerCase() ||
            body['emailDelivery'] != 'UNCONFIRMED' ||
            remaining is! int ||
            remaining < 0 ||
            remaining > 5 ||
            next == null) {
          _invalid();
        }
        return ResendResult(authorized: true, remaining: remaining, nextAt: next);
      });
}
