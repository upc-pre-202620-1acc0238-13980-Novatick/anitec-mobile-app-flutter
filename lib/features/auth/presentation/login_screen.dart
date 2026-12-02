import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/auth_repository.dart';
import 'auth_layout.dart';
import 'auth_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onNavigateToRegister,
    required this.onLogin,
    required this.busy,
    required this.problem,
    required this.notice,
    required this.onRetryRestore,
    required this.onRetryLogout,
    required this.logoutBlocked,
    required this.retryLogout,
    this.onForgotPasswordClick,
    this.onContinueVerification,
    this.unverified = false,
  });

  final VoidCallback onNavigateToRegister;
  final void Function(String email, String password, bool remember) onLogin;
  final bool busy;
  final AuthProblem? problem;
  final Notice? notice;
  final VoidCallback onRetryRestore;
  final VoidCallback onRetryLogout;
  final bool logoutBlocked;
  final bool retryLogout;
  final VoidCallback? onForgotPasswordClick;
  final VoidCallback? onContinueVerification;
  final bool unverified;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _email = '';
  String _password = '';
  bool _passwordVisible = false;
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = widget.problem == null
        ? null
        : switch (widget.problem!) {
            AuthProblem.credentials => l.auth_credentials,
            AuthProblem.unauthorized || AuthProblem.relogin => l.auth_relogin,
            AuthProblem.forbidden => l.auth_forbidden,
            AuthProblem.network => l.auth_network,
            AuthProblem.storage => l.auth_storage,
            AuthProblem.invalidResponse => l.auth_invalid_response,
            AuthProblem.server => l.auth_server,
          };
    final notice = widget.notice == Notice.remoteLogoutOk
        ? null
        : switch (widget.notice) {
            Notice.demo => l.auth_demo_register,
            Notice.recovery => l.auth_recovery,
            Notice.remoteLogoutFailed => l.auth_logout_failed,
            Notice.logoutIncomplete => l.auth_logout_incomplete,
            Notice.remoteOnly => l.auth_logout_remote_only,
            Notice.verified => l.reg_verified,
            _ => null,
          };

    return AuthViewport(
      children: [
        AuthIllustratedHeader(
          title: l.auth_title,
          illustration: 'login_hands_phone.png',
          description: l.auth_illustration,
          clipper: const LoginHeaderClipper(),
          login: true,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.auth_email)),
              AuthTextField(
                value: _email,
                onChanged: (v) => setState(() => _email = v),
                placeholder: l.auth_email_hint,
                enabled: !widget.busy,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.auth_password)),
              AuthTextField(
                value: _password,
                onChanged: (v) => setState(() => _password = v),
                placeholder: '*************',
                enabled: !widget.busy,
                obscure: true,
                passwordVisible: _passwordVisible,
                onTogglePassword: () => setState(() => _passwordVisible = !_passwordVisible),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: widget.onForgotPasswordClick,
                    child: Text(
                      l.auth_forgot,
                      style: poppinsStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primaryGreen),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: _rememberMe,
                        onChanged: (value) => setState(() => _rememberMe = value ?? false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      l.auth_remember,
                      style: poppinsStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              AuthPrimaryButton(
                label: widget.busy ? l.auth_loading : l.auth_access,
                enabled: !widget.busy &&
                    !widget.logoutBlocked &&
                    _email.trim().isNotEmpty &&
                    _password.isNotEmpty,
                onPressed: () {
                  widget.onLogin(_email, _password, _rememberMe);
                  setState(() => _password = '');
                },
              ),
              if (widget.unverified)
                TextButton(
                  onPressed: widget.busy ? null : widget.onContinueVerification,
                  child: Text(l.reg_continue, style: poppinsStyle(color: primaryGreen)),
                ),
              if (widget.retryLogout)
                TextButton(
                  onPressed: widget.busy ? null : widget.onRetryLogout,
                  child: Text(l.auth_retry_logout, style: poppinsStyle(color: primaryGreen)),
                ),
              if (notice != null) AuthMessage(notice),
              if (widget.problem == AuthProblem.network)
                TextButton(
                  onPressed: widget.busy ? null : widget.onRetryRestore,
                  child: Text(l.auth_restore, style: poppinsStyle(color: primaryGreen)),
                ),
              if (error != null) AuthMessage(error, isError: true),
              const SizedBox(height: 16),
              AuthPromptLink(
                prompt: l.auth_signup_prompt,
                action: l.auth_signup,
                onTap: widget.onNavigateToRegister,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
