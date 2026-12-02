import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/domain/auth_repository.dart';
import 'session_store.dart';

/// Port of `KeystoreSessionStore`: encrypted at rest, per-login generation and
/// verifiable invalidation. The Kotlin AES-GCM file format is replaced by the
/// platform keystore/keychain entry, but the observable contract is identical.
class SecureSessionStore implements SessionStore {
  SecureSessionStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const String _key = 'anitec.session.v2';
  static const String _backupKey = 'anitec.session.v2.bak';

  final FlutterSecureStorage _storage;

  @override
  Future<SessionRecord?> read() async {
    final raw = await _storage.read(key: _key) ?? await _storage.read(key: _backupKey);
    if (raw == null) return null;
    final record = SessionRecord.fromJson(jsonDecode(raw));
    if (record == null) {
      throw const FormatException('Session key absent; login required');
    }
    return record;
  }

  @override
  Future<void> write(SessionRecord record) async {
    await _storage.write(key: _backupKey, value: jsonEncode(record.toJson()));
    await _storage.write(key: _key, value: jsonEncode(record.toJson()));
    await _storage.delete(key: _backupKey);
  }

  @override
  Future<InvalidationResult> invalidate() async {
    var keyResult = Absence.verified;
    var filesResult = Absence.verified;
    try {
      await _storage.delete(key: _key);
      await _storage.delete(key: _backupKey);
    } catch (_) {
      keyResult = Absence.unknown;
      filesResult = Absence.unknown;
    }
    try {
      if (await _storage.read(key: _key) != null || await _storage.read(key: _backupKey) != null) {
        filesResult = Absence.failed;
      }
    } catch (_) {
      filesResult = Absence.unknown;
    }
    return InvalidationResult(keyResult, filesResult);
  }

  @override
  Future<void> clear() async {
    final result = await invalidate();
    if (!result.protected) {
      throw StateError('Session invalidation unconfirmed');
    }
  }
}
