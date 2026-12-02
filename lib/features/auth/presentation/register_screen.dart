import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/auth_repository.dart';
import '../domain/registration_repository.dart';
import 'auth_layout.dart';
import 'registration_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onSubmit,
    required this.state,
    required this.onNavigateToLogin,
  });

  final void Function(RegistrationForm form) onSubmit;
  final RegistrationUiState state;
  final VoidCallback onNavigateToLogin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String _names = '';
  String _lastNames = '';
  String _email = '';
  String _password = '';
  String _confirmPassword = '';
  bool _passwordVisible = false;
  bool _confirmVisible = false;
  Role _role = Role.GANADERO;
  bool _acceptTerms = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = widget.state.busy;
    return AuthViewport(
      children: [
        AuthIllustratedHeader(
          title: l.reg_title,
          illustration: 'register_hands_give.png',
          description: l.reg_illustration,
          clipper: const RegisterHeaderClipper(),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.reg_names)),
              AuthTextField(
                value: _names,
                onChanged: (v) => setState(() => _names = v),
                placeholder: 'Juan Carlos',
                enabled: !busy,
              ),
              const SizedBox(height: 14),
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.reg_last_names)),
              AuthTextField(
                value: _lastNames,
                onChanged: (v) => setState(() => _lastNames = v),
                placeholder: 'García Mendoza',
                enabled: !busy,
              ),
              const SizedBox(height: 14),
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.reg_email)),
              AuthTextField(
                value: _email,
                onChanged: (v) => setState(() => _email = v),
                placeholder: 'tucorreo@gmail.com',
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.reg_password)),
              AuthTextField(
                value: _password,
                onChanged: (v) => setState(() => _password = v),
                placeholder: '*************',
                enabled: !busy,
                obscure: true,
                passwordVisible: _passwordVisible,
                onTogglePassword: () => setState(() => _passwordVisible = !_passwordVisible),
              ),
              const SizedBox(height: 14),
              Align(alignment: Alignment.centerLeft, child: FieldLabel(l.reg_confirmation)),
              AuthTextField(
                value: _confirmPassword,
                onChanged: (v) => setState(() => _confirmPassword = v),
                placeholder: '*************',
                enabled: !busy,
                obscure: true,
                passwordVisible: _confirmVisible,
                onTogglePassword: () => setState(() => _confirmVisible = !_confirmVisible),
              ),
              const SizedBox(height: 20),
              _RoleSelector(
                role: _role,
                enabled: !busy,
                onSelect: (role) => setState(() => _role = role),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: busy ? null : () => setState(() => _acceptTerms = !_acceptTerms),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: _acceptTerms,
                        onChanged: busy ? null : (value) => setState(() => _acceptTerms = value ?? false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l.reg_terms,
                        style: poppinsStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              RegistrationFeedback(state: widget.state),
              const SizedBox(height: 8),
              AuthPrimaryButton(
                label: l.reg_create,
                enabled: !busy,
                onPressed: () {
                  final form = RegistrationForm(
                    name: _names,
                    lastName: _lastNames,
                    email: _email,
                    password: _password,
                    confirmation: _confirmPassword,
                    role: _role,
                    terms: _acceptTerms,
                  );
                  widget.onSubmit(form);
                  try {
                    RegistrationValidation.validate(form);
                    setState(() {
                      _password = '';
                      _confirmPassword = '';
                    });
                  } on RegistrationFailure {
                    // The view model reports the validation failure.
                  }
                },
              ),
              const SizedBox(height: 16),
              AuthPromptLink(
                prompt: l.reg_login_prompt,
                action: l.reg_login,
                onTap: widget.onNavigateToLogin,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({required this.role, required this.enabled, required this.onSelect});

  final Role role;
  final bool enabled;
  final ValueChanged<Role> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: fieldFill, borderRadius: BorderRadius.circular(16)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final half = constraints.maxWidth / 2;
          return SizedBox(
            height: 46,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 280),
                  left: role == Role.GANADERO ? 0 : half,
                  top: 0,
                  bottom: 0,
                  width: half,
                  child: Container(
                    decoration: BoxDecoration(
                      color: primaryGreenAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final option in [Role.GANADERO, Role.VETERINARIO])
                      Expanded(
                        child: GestureDetector(
                          onTap: enabled ? () => onSelect(option) : null,
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: Text(
                              option == Role.GANADERO ? l.reg_rancher : l.reg_vet,
                              style: poppinsStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: role == option ? Colors.white : neutralSlate,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
