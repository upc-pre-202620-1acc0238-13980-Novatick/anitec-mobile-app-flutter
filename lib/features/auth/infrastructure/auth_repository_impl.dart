import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/authorized_requests.dart';
import '../../../core/network/envelope.dart';
import '../../../core/session/session_store.dart';
import '../domain/auth_repository.dart';
import 'auth_api.dart';

class _Closing {
  _Closing(this.token);

  String? token;
  InvalidationResult local = InvalidationResult.unconfirmed;
  bool remote = false;
}

class _Mutex {
  Future<void> _last = Future<void>.value();

  Future<T> run<T>(Future<T> Function() action) async {
    final previous = _last;
    final completer = Completer<void>();
    _last = completer.future;
    await previous;
    try {
      return await action();
    } finally {
      completer.complete();
    }
  }
}

class AuthRepositoryImpl implements AuthRepository, AuthorizedRequests {
  AuthRepositoryImpl(this._api, this._store, {int Function()? now}) : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AuthApi _api;
  final SessionStore _store;
  final int Function() _now;

  int _epoch = 0;
  SessionRecord? _session;
  _Closing? _closing;
  final _rotation = _Mutex();
  final _identity = ValueNotifier<Profile?>(null);

  @override
  ValueNotifier<Profile?> get profile => _identity;

  Never _invalid() => throw AuthFailure(AuthProblem.invalidResponse);

  String _text(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    _invalid();
  }

  String _uuid(Object? value) {
    final text = _text(value);
    final parsed = _tryUuid(text);
    if (parsed == null) _invalid();
    return parsed;
  }

  String _roleName(Object? value) {
    final text = _text(value);
    if (!Role.values.any((role) => role.name == text)) _invalid();
    return text;
  }

  int _expiry(Object? seconds) {
    if (seconds is! int || seconds <= 0 || seconds > 604800) _invalid();
    return _now() + seconds * 1000;
  }

  Future<InvalidationResult> _invalidateSafely() async {
    try {
      return await _store.invalidate();
    } catch (_) {
      return InvalidationResult.unconfirmed;
    }
  }

  Future<void> _persist(SessionRecord session) async {
    try {
      if (session.persistent) {
        await _store.write(session);
      } else {
        await _store.clear();
      }
    } catch (_) {
      throw AuthFailure(AuthProblem.storage);
    }
  }

  void _checkEpoch(int epoch) {
    if (_epoch != epoch) throw AuthFailure(AuthProblem.relogin);
  }

  Future<void> _clearLocked() async {
    _session = null;
    _identity.value = null;
    try {
      await _store.clear();
    } catch (_) {
      // Clearing failures surface through the caller's storage handling.
    }
  }

  Profile _profileFrom(Map<dynamic, dynamic> dto) {
    final profile = Profile(
      id: _uuid(dto['id']),
      email: _text(dto['email']),
      name: _text(dto['name']),
      lastName: _text(dto['lastName']),
      role: Role.values.firstWhere((role) => role.name == _roleName(dto['role'])),
    );
    if (dto['emailVerified'] != true) _invalid();
    return profile;
  }

  Future<Profile> _authorized(SessionRecord session) async {
    final response = await _api.me('Bearer ${session.access}');
    final dto = envelopeMap(response);
    final profile = _profileFrom(dto);
    if (profile.id != session.accountId || profile.role.name != session.role) _invalid();
    return profile;
  }

  Future<T> _safe<T>(Future<T> Function() block) async {
    try {
      return await block();
    } on AuthFailure {
      rethrow;
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) rethrow;
      await Future<void>.delayed(Duration.zero);
      throw AuthFailure(error.type == DioExceptionType.connectionError ||
              error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.error is SocketException
          ? AuthProblem.network
          : AuthProblem.invalidResponse);
    } catch (_) {
      throw AuthFailure(AuthProblem.invalidResponse);
    }
  }

  @override
  Future<void> login(String email, String password, bool remember) => _safe(() async {
        final epoch = await _beginLogin();
        final Response<dynamic> response;
        try {
          response = await _api.login({'email': email.trim(), 'password': password});
        } on AuthFailure {
          rethrow;
        }
        if (response.statusCode == 401) {
          throw failureFromResponse(response).problem == AuthProblem.unauthorized
              ? AuthFailure(
                  AuthProblem.credentials,
                  status: 401,
                  code: failureFromResponse(response).code,
                  fields: failureFromResponse(response).fields,
                )
              : failureFromResponse(response);
        }
        final dto = envelopeMap(response);
        final session = SessionRecord(
          accountId: _uuid(dto['accountId']),
          email: _text(dto['email']),
          role: _roleName(dto['role']),
          access: _text(dto['accessToken']),
          refresh: _text(dto['refreshToken']),
          expiresAt: _expiry(dto['expiresIn']),
          persistent: remember,
        );
        final profile = await _authorized(session);
        _checkEpoch(epoch);
        await _persist(session);
        _session = session;
        _identity.value = profile;
      });

  Future<int> _beginLogin() async {
    if (_closing != null && !_closing!.local.protected) {
      _closing!.local = await _invalidateSafely();
      if (!_closing!.local.protected) throw AuthFailure(AuthProblem.storage);
    }
    _epoch++;
    await _clearLocked();
    _closing = null;
    return _epoch;
  }

  @override
  Future<void> restore() {
    final epoch = _epoch;
    return _safe(() => _restore(epoch).timeout(
      const Duration(seconds: 75),
      onTimeout: () {
        _checkEpoch(epoch);
        _epoch++;
        throw AuthFailure(AuthProblem.network);
      },
    ));
  }

  Future<void> _restore(int epoch) async {
    if (_closing != null) return;
    SessionRecord? session = _session;
    if (session == null) {
      try {
        session = await _store.read();
      } catch (_) {
        _checkEpoch(epoch);
        await _clearLocked();
        throw AuthFailure(AuthProblem.storage);
      }
    }
    _checkEpoch(epoch);
    if (session == null) return;
    _tryUuid(session.accountId) ?? _invalid();
    _text(session.email);
    _roleName(session.role);
    _text(session.access);
    _text(session.refresh);
    _session = session;
    try {
      if (session.pendingId != null || session.expiresAt <= _now()) {
        await _rotate(session, epoch);
        _checkEpoch(epoch);
        session = _session ?? _invalid();
      }
      Profile profile;
      try {
        profile = await _authorized(session);
      } on AuthFailure catch (failure) {
        if (failure.status != 401 || failure.code != 'ACCESS_TOKEN_EXPIRED') rethrow;
        await _rotate(session, epoch);
        _checkEpoch(epoch);
        profile = await _authorized(_session ?? _invalid());
      }
      _checkEpoch(epoch);
      _identity.value = profile;
    } on AuthFailure catch (failure) {
      if (failure.problem == AuthProblem.unauthorized ||
          failure.problem == AuthProblem.relogin ||
          failure.problem == AuthProblem.invalidResponse) {
        if (_epoch == epoch) {
          _epoch++;
          await _clearLocked();
        }
      }
      rethrow;
    }
  }

  @override
  Future<void> refresh() => _safe(() async {
        final session = _session;
        if (session == null) throw AuthFailure(AuthProblem.relogin);
        final epoch = _epoch;
        try {
          await _rotate(session, epoch);
        } on AuthFailure catch (failure) {
          if (failure.problem == AuthProblem.unauthorized || failure.problem == AuthProblem.relogin) {
            if (_epoch == epoch) {
              _epoch++;
              await _clearLocked();
            }
          }
          rethrow;
        }
      });

  Future<void> _rotate(SessionRecord expected, int epoch) => _rotation.run(() async {
        _checkEpoch(epoch);
        final current = _session ?? (throw AuthFailure(AuthProblem.relogin));
        if (!identical(current, expected) && current.pendingId == null) return;
        final pending = current.pendingId != null
            ? current
            : current.pending(_randomUuid(), _now());
        final started = pending.pendingSince ?? (throw AuthFailure(AuthProblem.relogin));
        if (_now() < started || _now() - started >= 60000) throw AuthFailure(AuthProblem.relogin);
        await _persist(pending);
        _session = pending;
        final response = await _api.refresh({
          'refreshToken': pending.refresh,
          'operationId': pending.pendingId,
        });
        final dto = envelopeMap(response);
        final updated = pending.copyWith(
          access: _text(dto['accessToken']),
          refresh: _text(dto['refreshToken']),
          expiresAt: _expiry(dto['expiresIn']),
          clearPending: true,
        );
        _checkEpoch(epoch);
        await _persist(updated);
        _session = updated;
      });

  @override
  Future<Object?> execute(
    Future<Response<dynamic>> Function(String bearer) request, {
    int expected = 200,
  }) =>
      _safe(() async {
        if (_closing != null || _identity.value == null) throw AuthFailure(AuthProblem.relogin);
        final initial = _session ?? (throw AuthFailure(AuthProblem.relogin));
        final epoch = _epoch;
        try {
          var current = initial;
          if (current.pendingId != null || current.expiresAt <= _now()) {
            await _rotate(current, epoch);
            _checkEpoch(epoch);
            current = _session ?? (throw AuthFailure(AuthProblem.relogin));
          }
          Object? value;
          try {
            value = _read(await request('Bearer ${current.access}'), expected);
          } on AuthFailure catch (failure) {
            _checkEpoch(epoch);
            if (failure.status != 401 || failure.code != 'ACCESS_TOKEN_EXPIRED') rethrow;
            await _rotate(current, epoch);
            _checkEpoch(epoch);
            final renewed = _session ?? (throw AuthFailure(AuthProblem.relogin));
            value = _read(await request('Bearer ${renewed.access}'), expected);
          }
          _checkEpoch(epoch);
          return value;
        } on AuthFailure catch (failure) {
          _checkEpoch(epoch);
          if (failure.status == 401 || failure.problem == AuthProblem.relogin) {
            await logoutLocally();
          }
          rethrow;
        }
      });

  Object? _read(Response<dynamic> response, int expected) {
    if (response.statusCode != expected) throw failureFromResponse(response);
    final envelope = parseEnvelope(response.data);
    if (envelope == null ||
        envelope.success != true ||
        envelope.message == null ||
        envelope.timestamp == null) {
      invalidResponse();
    }
    return envelope.data;
  }

  @override
  Future<LogoutHandle> logoutLocally() async {
    final target = _closing ?? _Closing(_session?.refresh);
    _closing = target;
    _epoch++;
    _session = null;
    _identity.value = null;
    target.local = await _invalidateSafely();
    return LogoutHandle(() async {
      final token = target.token;
      bool confirmed = target.remote;
      if (!confirmed && token != null) {
        try {
          final response = await _api
              .logout({'refreshToken': token})
              .timeout(const Duration(seconds: 15));
          final envelope = parseEnvelope(response.data);
          confirmed = response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300 &&
              envelope != null &&
              envelope.success == true &&
              envelope.message != null &&
              envelope.timestamp != null;
        } catch (_) {
          confirmed = false;
        }
      }
      target.remote = confirmed;
      if (confirmed) target.token = null;
      return LogoutResult(local: target.local, remoteConfirmed: confirmed);
    });
  }

  static String? _tryUuid(String value) {
    final match = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).firstMatch(value);
    if (match == null || value != value.toLowerCase()) return null;
    return value;
  }

  static String _randomUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
