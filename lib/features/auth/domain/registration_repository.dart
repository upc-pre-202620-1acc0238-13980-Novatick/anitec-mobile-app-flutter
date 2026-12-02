import 'dart:convert';

import 'auth_repository.dart';

enum RegistrationIssue {
  fields,
  passwordBytes,
  passwordComplexity,
  confirmation,
  terms,
  otp,
  context,
}

class RegistrationFailure implements Exception {
  RegistrationFailure({
    this.issue,
    this.status = 0,
    this.code,
    this.fields = const [],
    this.retryAt,
  });

  final RegistrationIssue? issue;
  final int status;
  final String? code;
  final List<String> fields;
  final int? retryAt;

  @override
  String toString() => 'RegistrationFailure($code, $status)';
}

class RegistrationForm {
  const RegistrationForm({
    required this.name,
    required this.lastName,
    required this.email,
    required this.password,
    required this.confirmation,
    required this.role,
    required this.terms,
  });

  final String name;
  final String lastName;
  final String email;
  final String password;
  final String confirmation;
  final Role role;
  final bool terms;

  @override
  String toString() => 'RegistrationForm(REDACTED)';
}

class RegistrationValidation {
  const RegistrationValidation._();

  static final RegExp _email = RegExp(r'[^\s@]+@[^\s@]+\.[^\s@]+');

  static bool email(String value) => _email.hasMatch(value.trim());

  static bool otp(String value) =>
      value.length == 6 && value.split('').every((c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57);

  static void validate(RegistrationForm form) {
    final name = form.name.trim();
    final lastName = form.lastName.trim();
    final email = form.email.trim();
    if (name.isEmpty ||
        name.length > 100 ||
        lastName.isEmpty ||
        lastName.length > 100 ||
        email.length > 150 ||
        !RegistrationValidation.email(form.email)) {
      throw RegistrationFailure(issue: RegistrationIssue.fields);
    }
    if (utf8.encode(form.password).length > 72) {
      throw RegistrationFailure(issue: RegistrationIssue.passwordBytes);
    }
    final complexity =
        RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[^A-Za-z0-9\s]).{8,}$').hasMatch(form.password);
    if (!complexity) {
      throw RegistrationFailure(issue: RegistrationIssue.passwordComplexity);
    }
    if (form.password != form.confirmation) {
      throw RegistrationFailure(issue: RegistrationIssue.confirmation);
    }
    if (!form.terms) {
      throw RegistrationFailure(issue: RegistrationIssue.terms);
    }
  }
}

class RegistrationResult {
  const RegistrationResult(this.accountId, this.email);

  final String accountId;
  final String email;
}

class ResendResult {
  const ResendResult({required this.authorized, this.remaining, this.nextAt});

  final bool authorized;
  final int? remaining;
  final int? nextAt;
}

abstract class RegistrationRepository {
  Future<RegistrationResult> register(RegistrationForm form, String language);

  Future<void> verify(String email, String code, String? password);

  Future<ResendResult> resend(String email, String? password, String language);
}
