import 'dart:math';

import '../../features/auth/domain/auth_repository.dart';

/// Never expose a `toString()` containing credentials.
class SessionRecord {
  SessionRecord({
    required this.accountId,
    required this.email,
    required this.role,
    required this.access,
    required this.refresh,
    required this.expiresAt,
    required this.persistent,
    this.pendingId,
    this.pendingSince,
    String? generation,
  }) : generation = generation ?? _uuid();

  final String accountId;
  final String email;
  final String role;
  final String access;
  final String refresh;
  final int expiresAt;
  final bool persistent;
  final String? pendingId;
  final int? pendingSince;
  final String generation;

  SessionRecord pending(String id, int now) => SessionRecord(
        accountId: accountId,
        email: email,
        role: role,
        access: access,
        refresh: refresh,
        expiresAt: expiresAt,
        persistent: persistent,
        pendingId: id,
        pendingSince: now,
        generation: generation,
      );

  SessionRecord copyWith({
    String? access,
    String? refresh,
    int? expiresAt,
    String? pendingId,
    int? pendingSince,
    bool clearPending = false,
  }) =>
      SessionRecord(
        accountId: accountId,
        email: email,
        role: role,
        access: access ?? this.access,
        refresh: refresh ?? this.refresh,
        expiresAt: expiresAt ?? this.expiresAt,
        persistent: persistent,
        pendingId: clearPending ? null : (pendingId ?? this.pendingId),
        pendingSince: clearPending ? null : (pendingSince ?? this.pendingSince),
        generation: generation,
      );

  Map<String, dynamic> toJson() => {
        'accountId': accountId,
        'email': email,
        'role': role,
        'access': access,
        'refresh': refresh,
        'expiresAt': expiresAt,
        'persistent': persistent,
        'pendingId': pendingId,
        'pendingSince': pendingSince,
        'generation': generation,
      };

  static SessionRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final accountId = raw['accountId'];
    final email = raw['email'];
    final role = raw['role'];
    final access = raw['access'];
    final refresh = raw['refresh'];
    final expiresAt = raw['expiresAt'];
    final persistent = raw['persistent'];
    final generation = raw['generation'];
    if (accountId is! String ||
        email is! String ||
        role is! String ||
        access is! String ||
        refresh is! String ||
        expiresAt is! int ||
        persistent is! bool ||
        generation is! String) {
      return null;
    }
    return SessionRecord(
      accountId: accountId,
      email: email,
      role: role,
      access: access,
      refresh: refresh,
      expiresAt: expiresAt,
      persistent: persistent,
      pendingId: raw['pendingId'] as String?,
      pendingSince: raw['pendingSince'] as int?,
      generation: generation,
    );
  }

  @override
  String toString() => 'SessionRecord(REDACTED)';

  static String _uuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

abstract class SessionStore {
  Future<SessionRecord?> read();

  Future<void> write(SessionRecord record);

  Future<InvalidationResult> invalidate();

  Future<void> clear();
}
