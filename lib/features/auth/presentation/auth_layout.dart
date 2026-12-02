import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/registration_repository.dart';
import 'registration_view_model.dart';

/// `AuthViewport`: white, horizontally safe, max 480 wide, scrollable.
class AuthViewport extends StatelessWidget {
  const AuthViewport({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `AuthIllustratedHeader`.
class AuthIllustratedHeader extends StatelessWidget {
  const AuthIllustratedHeader({
    super.key,
    required this.title,
    required this.illustration,
    required this.description,
    required this.clipper,
    this.login = false,
  });

  final String title;
  final String illustration;
  final String description;
  final CustomClipper<Path> clipper;
  final bool login;

  @override
  Widget build(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    final textScale = MediaQuery.textScalerOf(context).scale(38) / 38;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = (width / 393).clamp(0.75, 1.1);
        final extraHeight = textScale > 1 ? (textScale - 1) * 92 : 0.0;
        final headerHeight = (login ? 480.0 : 250.0) * scale + extraHeight;
        final illustrationHeight = (login ? 520.0 : 260.0) * scale - statusBar;
        final illustrationWidth = width * (textScale > 1.2 ? 0.58 : (login ? 0.81 : 0.72));
        return SizedBox(
          height: headerHeight,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: HeaderShape(
                  clipper: clipper,
                  child: const ColoredBox(color: primaryGreenAccent),
                ),
              ),
              Positioned(
                top: statusBar,
                right: -(login ? 15.0 : 10.0) * scale,
                width: illustrationWidth,
                height: illustrationHeight,
                child: Image.asset(
                  'assets/images/$illustration',
                  semanticLabel: description,
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),
              Positioned(
                left: 24,
                right: width * (login ? 0.35 : 0.32),
                top: 24 + statusBar,
                bottom: (login ? 184.0 : 62.0) * scale,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    title,
                    style: poppinsStyle(
                      fontSize: login ? 38 : 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: login ? 44 : 42,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// `AuthTextField`.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.placeholder,
    required this.enabled,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    this.passwordVisible = false,
    this.onTogglePassword,
    this.inputFormatters,
    this.maxLines = 1,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String placeholder;
  final bool enabled;
  final TextInputType keyboardType;
  final bool obscure;
  final bool passwordVisible;
  final VoidCallback? onTogglePassword;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant AuthTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      enabled: widget.enabled,
      obscureText: widget.obscure && !widget.passwordVisible,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      maxLines: widget.maxLines,
      style: poppinsStyle(fontSize: 14, height: 21),
      decoration: InputDecoration(
        hintText: widget.placeholder,
        hintStyle: poppinsStyle(fontSize: 14, height: 21, color: neutralSlate),
        filled: true,
        fillColor: fieldFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        constraints: const BoxConstraints(minHeight: 56),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        suffixIcon: widget.onTogglePassword == null
            ? null
            : IconButton(
                onPressed: widget.enabled ? widget.onTogglePassword : null,
                icon: SvgIcon(
                  widget.passwordVisible ? 'ic_eye_on' : 'ic_eye_off',
                  size: 22,
                  color: neutralSlate,
                ),
                tooltip: AppLocalizations.of(context).auth_toggle_password,
              ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: poppinsStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      );
}

class AuthMessage extends StatelessWidget {
  const AuthMessage(this.message, {super.key, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : neutralDark.withValues(alpha: 0.8);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message, style: poppinsStyle(fontSize: 13, height: 20, color: color)),
    );
  }
}

/// `RegistrationFeedback`.
class RegistrationFeedback extends StatelessWidget {
  const RegistrationFeedback({
    super.key,
    required this.state,
    this.compactVerification = false,
    this.now,
  });

  final RegistrationUiState state;
  final bool compactVerification;
  final int? now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final clock = now ?? DateTime.now().millisecondsSinceEpoch;
    final timedCode = const {
      'RESEND_COOLDOWN',
      'VERIFICATION_RESEND_LIMIT',
      'VERIFICATION_ORIGIN_LIMIT',
    }.contains(state.errorCode);
    final deadline = [state.waitUntil ?? 0, state.verifyWaitUntil ?? 0].reduce((a, b) => a > b ? a : b);
    final hideTimed = timedCode && deadline > 0 && (compactVerification || deadline <= clock);

    final error = switch (state.issue) {
      RegistrationIssue.passwordBytes => l.reg_password_bytes,
      RegistrationIssue.passwordComplexity => l.reg_password_complexity,
      RegistrationIssue.confirmation => l.reg_confirmation_error,
      RegistrationIssue.terms => l.reg_terms_error,
      RegistrationIssue.otp => l.reg_otp_error,
      RegistrationIssue.context => l.reg_context_error,
      RegistrationIssue.fields => l.reg_fields_error,
      null => () {
          if (hideTimed) return null;
          return switch (state.errorCode) {
            'EMAIL_ALREADY_REGISTERED' => l.reg_existing,
            'CODE_EXPIRED' => l.reg_expired,
            'CODE_ATTEMPTS_EXCEEDED' => l.reg_attempts,
            'INVALID_CODE' => l.reg_invalid_code,
            'RESEND_COOLDOWN' || 'VERIFICATION_RESEND_LIMIT' || 'VERIFICATION_ORIGIN_LIMIT' => l.reg_wait,
            'VERIFICATION_NOT_PENDING' => l.reg_not_pending,
            'EMAIL_UNAVAILABLE' => l.reg_unavailable,
            'VALIDATION_ERROR' => l.reg_fields_error,
            'NETWORK_UNCERTAIN' => l.reg_uncertain,
            null => null,
            _ => l.reg_error,
          };
        }(),
    };

    final widgets = <Widget>[
      if (error != null) AuthMessage(error, isError: true),
      if (state.fields.isNotEmpty)
        AuthMessage(
          state.fields
              .map((field) => switch (field) {
                    'name' => l.reg_names,
                    'lastName' => l.reg_last_names,
                    'email' => l.reg_email,
                    'password' => l.reg_password,
                    'code' => l.reg_verify,
                    _ => l.reg_fields_error,
                  })
              .join(', '),
          isError: true,
        ),
      if (error == null && (!timedCode || (deadline > 0 && deadline <= clock)) && !compactVerification)
        if (state.notice != null)
          AuthMessage(switch (state.notice!) {
            RegistrationNotice.pending => l.reg_pending,
            RegistrationNotice.genericResend => l.reg_generic_resend,
            RegistrationNotice.authorizedResend => l.reg_authorized_resend,
            RegistrationNotice.changeEmail => l.reg_change_notice,
          }),
      if (!compactVerification && state.remaining != null)
        AuthMessage(l.reg_remaining(state.remaining!)),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widgets);
  }
}

/// Primary green call-to-action used across the auth flow.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.fontSize = 20,
    this.height = 54,
    this.textKey,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final double fontSize;
  final double height;
  final Key? textKey;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(minWidth: double.infinity, minHeight: height),
        child: FilledButton(
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: primaryGreenAccent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: authDisabledFill,
            disabledForegroundColor: authDisabledInk,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(
            label,
            key: textKey,
            style: poppinsStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: enabled ? Colors.white : authDisabledInk),
          ),
        ),
      );
}

/// Attributed prompt + action link, matching the Compose annotated strings.
class AuthPromptLink extends StatelessWidget {
  const AuthPromptLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: RichText(
          textScaler: MediaQuery.textScalerOf(context),
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: prompt,
                style: poppinsStyle(fontSize: 13, color: primaryGreenAccent),
              ),
              TextSpan(
                text: action,
                style: poppinsStyle(fontSize: 13, color: primaryGreen, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );
}
