import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';

enum Notice { demo, recovery, remoteLogoutFailed, remoteLogoutOk, logoutIncomplete, remoteOnly, verified }

class LoginUiState {
  const LoginUiState({
    this.busy = false,
    this.restoring = true,
    this.problem,
    this.notice,
    this.logoutBlocked = false,
    this.retryLogout = false,
    this.unverified = false,
  });

  final bool busy;
  final bool restoring;
  final AuthProblem? problem;
  final Notice? notice;
  final bool logoutBlocked;
  final bool retryLogout;
  final bool unverified;

  LoginUiState copyWith({
    bool? busy,
    bool? restoring,
    AuthProblem? problem,
    Notice? notice,
    bool? logoutBlocked,
    bool? retryLogout,
    bool? unverified,
    bool clearProblem = false,
    bool clearNotice = false,
  }) =>
      LoginUiState(
        busy: busy ?? this.busy,
        restoring: restoring ?? this.restoring,
        problem: clearProblem ? null : (problem ?? this.problem),
        notice: clearNotice ? null : (notice ?? this.notice),
        logoutBlocked: logoutBlocked ?? this.logoutBlocked,
        retryLogout: retryLogout ?? this.retryLogout,
        unverified: unverified ?? this.unverified,
      );
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository) {
    restore();
  }

  final AuthRepository _repository;

  ValueNotifier<Profile?> get profile => _repository.profile;

  LoginUiState _state = const LoginUiState();
  LoginUiState get uiState => _state;

  int _action = 0;
  bool _firstRestore = true;
  _Pending? _pending;
  int _verificationGeneration = 0;

  void _set(LoginUiState value) {
    _state = value;
    notifyListeners();
  }

  void clearVerificationContext() {
    _verificationGeneration++;
    _pending = null;
    _set(_state.copyWith(unverified: false));
  }

  void continueVerification(void Function(String email, String? password) start) {
    final context = _pending;
    if (context == null) return;
    clearVerificationContext();
    start(context.email, context.password);
  }

  Future<void> restore() async {
    if (_state.busy) return;
    final id = ++_action;
    final initial = _firstRestore;
    _firstRestore = false;
    _set(_state.copyWith(busy: true, restoring: initial, clearProblem: true));
    try {
      await _repository.restore();
    } on AuthFailure catch (failure) {
      if (id == _action) _set(_state.copyWith(problem: failure.problem));
    } finally {
      if (id == _action) _set(_state.copyWith(busy: false, restoring: false));
    }
  }

  Future<void> login(String email, String password, bool remember) async {
    if (_state.busy || _state.logoutBlocked) return;
    final id = ++_action;
    clearVerificationContext();
    final contextId = _verificationGeneration;
    _set(const LoginUiState(busy: true, restoring: false));
    try {
      await _repository.login(email, password, remember);
    } on AuthFailure catch (failure) {
      if (id == _action) {
        if (failure.code == 'EMAIL_NOT_VERIFIED' && contextId == _verificationGeneration) {
          _pending = _Pending(email.trim(), password);
        }
        _set(_state.copyWith(problem: failure.problem, unverified: _pending != null));
      }
    } finally {
      if (id == _action) _set(_state.copyWith(busy: false));
    }
  }

  void notice(Notice value) => _set(_state.copyWith(notice: value));

  Future<void> logout() async {
    clearVerificationContext();
    final id = ++_action;
    LogoutHandle handle;
    try {
      handle = await _repository.logoutLocally();
    } catch (_) {
      _set(const LoginUiState(restoring: false, problem: AuthProblem.storage));
      return;
    }
    _set(const LoginUiState(restoring: false, busy: true, logoutBlocked: true));
    final result = await handle.revoke();
    if (id != _action) return;
    final notice = result.local.protected && result.remoteConfirmed
        ? Notice.remoteLogoutOk
        : result.local.protected
            ? Notice.remoteLogoutFailed
            : result.remoteConfirmed
                ? Notice.remoteOnly
                : Notice.logoutIncomplete;
    _set(LoginUiState(
      restoring: false,
      logoutBlocked: !result.local.protected,
      retryLogout: !result.local.protected || !result.remoteConfirmed,
      notice: notice,
    ));
  }

  @override
  void dispose() {
    _pending = null;
    super.dispose();
  }
}

class _Pending {
  const _Pending(this.email, this.password);

  final String email;
  final String password;
}
