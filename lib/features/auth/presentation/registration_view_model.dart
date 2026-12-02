import 'package:flutter/foundation.dart';

import '../domain/registration_repository.dart';

enum RegistrationStep { form, verify, complete }

enum RegistrationNotice { pending, genericResend, authorizedResend, changeEmail }

class RegistrationUiState {
  const RegistrationUiState({
    this.step = RegistrationStep.form,
    this.email = '',
    this.busy = false,
    this.issue,
    this.errorCode,
    this.fields = const [],
    this.waitUntil,
    this.verifyWaitUntil,
    this.remaining,
    this.notice,
    this.codeVersion = 0,
    this.passwordPrompt = false,
    this.draftRevision = 0,
  });

  final RegistrationStep step;
  final String email;
  final bool busy;
  final RegistrationIssue? issue;
  final String? errorCode;
  final List<String> fields;
  final int? waitUntil;
  final int? verifyWaitUntil;
  final int? remaining;
  final RegistrationNotice? notice;
  final int codeVersion;
  final bool passwordPrompt;
  final int draftRevision;

  RegistrationUiState copyWith({
    RegistrationStep? step,
    String? email,
    bool? busy,
    RegistrationIssue? issue,
    String? errorCode,
    List<String>? fields,
    int? waitUntil,
    int? verifyWaitUntil,
    int? remaining,
    RegistrationNotice? notice,
    int? codeVersion,
    bool? passwordPrompt,
    int? draftRevision,
    bool clearIssue = false,
    bool clearError = false,
    bool clearNotice = false,
    bool clearWait = false,
    bool clearRemaining = false,
  }) =>
      RegistrationUiState(
        step: step ?? this.step,
        email: email ?? this.email,
        busy: busy ?? this.busy,
        issue: clearIssue ? null : (issue ?? this.issue),
        errorCode: clearError ? null : (errorCode ?? this.errorCode),
        fields: fields ?? this.fields,
        waitUntil: clearWait ? null : (waitUntil ?? this.waitUntil),
        verifyWaitUntil: verifyWaitUntil ?? this.verifyWaitUntil,
        remaining: clearRemaining ? null : (remaining ?? this.remaining),
        notice: clearNotice ? null : (notice ?? this.notice),
        codeVersion: codeVersion ?? this.codeVersion,
        passwordPrompt: passwordPrompt ?? this.passwordPrompt,
        draftRevision: draftRevision ?? this.draftRevision,
      );
}

class RegistrationViewModel extends ChangeNotifier {
  RegistrationViewModel(this._repository, {int Function()? now}) : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final RegistrationRepository _repository;
  final int Function() _now;

  RegistrationUiState _state = const RegistrationUiState();
  RegistrationUiState get uiState => _state;

  String? _password;
  int _generation = 0;
  String _resendDraft = '';

  void _set(RegistrationUiState value) {
    _state = value;
    notifyListeners();
  }

  String passwordDraftForEntry() => _resendDraft;

  void updatePasswordDraft(String value) {
    _resendDraft = value;
    _set(_state.copyWith(draftRevision: _state.draftRevision + 1));
  }

  void dismissPasswordPrompt() {
    _resendDraft = '';
    _set(_state.copyWith(passwordPrompt: false, clearIssue: true));
  }

  void abandon({bool changingEmail = false}) {
    _generation++;
    _password = null;
    _resendDraft = '';
    _set(RegistrationUiState(notice: changingEmail ? RegistrationNotice.changeEmail : null));
  }

  void continueVerification(String email, String? credential) {
    abandon();
    if (!RegistrationValidation.email(email)) {
      _set(_state.copyWith(issue: RegistrationIssue.fields));
      return;
    }
    _password = credential != null && credential.length <= 256 ? credential : null;
    _set(RegistrationUiState(
      step: RegistrationStep.verify,
      email: email.trim(),
      notice: RegistrationNotice.pending,
    ));
  }

  Future<void> register(RegistrationForm form, String language) async {
    if (_state.busy) return;
    try {
      RegistrationValidation.validate(form);
    } on RegistrationFailure catch (failure) {
      _fail(failure);
      return;
    }
    final id = ++_generation;
    _password = null;
    _set(_state.copyWith(busy: true, clearIssue: true, clearError: true, fields: const []));
    try {
      final result = await _repository.register(form, language);
      if (id == _generation) {
        _password = form.password;
        _set(RegistrationUiState(
          step: RegistrationStep.verify,
          email: result.email,
          notice: RegistrationNotice.pending,
        ));
      }
    } on RegistrationFailure catch (failure) {
      if (id == _generation) _fail(failure);
    } finally {
      if (id == _generation) _set(_state.copyWith(busy: false));
    }
  }

  Future<void> verify(String code) async {
    if (_state.busy ||
        _state.step != RegistrationStep.verify ||
        _now() < (_state.verifyWaitUntil ?? 0)) {
      return;
    }
    if (!RegistrationValidation.otp(code)) {
      _fail(RegistrationFailure(issue: RegistrationIssue.otp));
      return;
    }
    await _run(() => _repository.verify(_state.email, code, _password), verifying: true);
  }

  Future<void> resend(String? credential, String language) async {
    if (_state.busy ||
        _state.step != RegistrationStep.verify ||
        _now() < (_state.waitUntil ?? 0)) {
      return;
    }
    final secret = credential != null && credential.isNotEmpty ? credential : _password;
    if (secret == null) {
      _set(_state.copyWith(passwordPrompt: true, clearIssue: true, clearError: true));
      return;
    }
    if (secret.length > 256) {
      _set(_state.copyWith(passwordPrompt: true, issue: RegistrationIssue.context));
      return;
    }
    _resendDraft = '';
    _set(_state.copyWith(passwordPrompt: false));
    _password = secret;
    await _run(() => _repository.resend(_state.email, secret, language), resend: true);
  }

  void _fail(RegistrationFailure failure, {bool verifying = false}) {
    final waitValues = [_state.waitUntil, failure.retryAt].whereType<int>();
    final verifyValues = [_state.verifyWaitUntil, failure.retryAt].whereType<int>();
    _set(_state.copyWith(
      issue: failure.issue,
      errorCode: failure.code,
      fields: failure.fields,
      waitUntil: verifying
          ? _state.waitUntil
          : (waitValues.isEmpty ? null : waitValues.reduce((a, b) => a > b ? a : b)),
      verifyWaitUntil: verifying
          ? (verifyValues.isEmpty ? null : verifyValues.reduce((a, b) => a > b ? a : b))
          : _state.verifyWaitUntil,
    ));
  }

  Future<void> _run(Future<Object?> Function() action, {bool resend = false, bool verifying = false}) async {
    final id = _generation;
    _set(_state.copyWith(busy: true, clearIssue: true, clearError: true, fields: const []));
    try {
      final result = await action();
      if (id != _generation) return;
      if (resend) {
        final value = result as ResendResult;
        if (!value.authorized) _password = null;
        _set(_state.copyWith(
          notice: value.authorized ? RegistrationNotice.authorizedResend : RegistrationNotice.genericResend,
          remaining: value.remaining,
          waitUntil: value.nextAt,
          codeVersion: _state.codeVersion + (value.authorized ? 1 : 0),
        ));
      } else {
        _password = null;
        _resendDraft = '';
        _set(RegistrationUiState(step: RegistrationStep.complete, email: _state.email));
      }
    } on RegistrationFailure catch (failure) {
      if (id == _generation) _fail(failure, verifying: verifying);
    } finally {
      if (id == _generation) _set(_state.copyWith(busy: false));
    }
  }

  @override
  void dispose() {
    _password = null;
    _resendDraft = '';
    _generation++;
    super.dispose();
  }
}
