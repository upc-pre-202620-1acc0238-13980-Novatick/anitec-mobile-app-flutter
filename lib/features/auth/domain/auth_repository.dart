import 'package:flutter/foundation.dart';

enum Role { // ignore: constant_identifier_names
  GANADERO, // ignore: constant_identifier_names
  VETERINARIO, // ignore: constant_identifier_names
}

class Profile {
  const Profile({
    required this.id,
    required this.email,
    required this.name,
    required this.lastName,
    required this.role,
  });

  final String id;
  final String email;
  final String name;
  final String lastName;
  final Role role;

  @override
  String toString() => 'Profile($id)';
}

enum AuthProblem {
  credentials,
  unauthorized,
  forbidden,
  network,
  server,
  invalidResponse,
  storage,
  relogin,
}

class AuthFailure implements Exception {
  AuthFailure(this.problem, {this.status = 0, this.code, this.fields = const []});

  final AuthProblem problem;
  final int status;
  final String? code;
  final List<MapEntry<String, String>> fields;

  @override
  String toString() => 'AuthFailure(${problem.name}, $status)';
}

class Absence {
  const Absence._(this.name);

  final String name;

  static const verified = Absence._('VERIFIED');
  static const failed = Absence._('FAILED');
  static const unknown = Absence._('UNKNOWN');
}

class InvalidationResult {
  const InvalidationResult(this.key, this.files);

  final Absence key;
  final Absence files;

  bool get protected => key == Absence.verified || files == Absence.verified;

  static const unconfirmed = InvalidationResult(Absence.unknown, Absence.unknown);
}

class LogoutResult {
  const LogoutResult({required this.local, required this.remoteConfirmed});

  final InvalidationResult local;
  final bool remoteConfirmed;
}

/// Port of `AuthRepository`; `logoutLocally` clears the identity before
/// returning the remote-revocation operation.
abstract class AuthRepository {
  ValueNotifier<Profile?> get profile;

  Future<void> login(String email, String password, bool remember);

  Future<void> restore();

  Future<void> refresh();

  Future<LogoutHandle> logoutLocally();
}

class LogoutHandle {
  const LogoutHandle(this.revoke);

  final Future<LogoutResult> Function() revoke;
}
