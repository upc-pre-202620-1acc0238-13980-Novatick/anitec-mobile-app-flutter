import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/registration_repository.dart';
import 'auth_layout.dart';
import 'registration_view_model.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.state,
    required this.onVerify,
    required this.onChangeEmailClick,
    required this.onResend,
    required this.onLogin,
    required this.passwordDraft,
    required this.onPasswordChange,
    required this.onDismissPassword,
  });

  final RegistrationUiState state;
  final ValueChanged<String> onVerify;
  final VoidCallback onChangeEmailClick;
  final ValueChanged<String?> onResend;
  final VoidCallback onLogin;
  final String Function() passwordDraft;
  final ValueChanged<String> onPasswordChange;
  final VoidCallback onDismissPassword;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  String _otp = '';
  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _clock;
  int _now = DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
    _syncClock();
  }

  @override
  void didUpdateWidget(covariant VerifyEmailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.codeVersion != widget.state.codeVersion ||
        oldWidget.state.email != widget.state.email) {
      _otp = '';
      _otpController.clear();
    }
    _syncClock();
  }

  void _syncClock() {
    final deadline = [
      widget.state.waitUntil ?? 0,
      widget.state.verifyWaitUntil ?? 0,
    ].reduce((a, b) => a > b ? a : b);
    if (deadline > DateTime.now().millisecondsSinceEpoch) {
      _clock ??= Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _now = DateTime.now().millisecondsSinceEpoch);
        _syncClock();
      });
    } else {
      _clock?.cancel();
      _clock = null;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    final waiting = (state.waitUntil ?? 0) > _now;
    final verifyWaiting = (state.verifyWaitUntil ?? 0) > _now;
    final secondary = neutralDark.withValues(alpha: 0.72);
    final secondsLeft = (((state.waitUntil ?? 0) - _now + 999) ~/ 1000).clamp(0, 1 << 31);

    return Stack(
      children: [
        AuthViewport(
          children: [
            HeaderShape(
              clipper: const VerifyHeaderClipper(),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 126),
                color: primaryGreenAccent,
                padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Text(
                    l.reg_verify_title,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(
                      fontSize: 36,
                      height: 42,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Text(
                    l.reg_code_prompt,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(fontSize: 15, fontWeight: FontWeight.w600, color: secondary),
                  ),
                  Text(
                    state.email,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(fontSize: 16, fontWeight: FontWeight.w700, color: primaryGreen),
                  ),
                  const SizedBox(height: 16),
                  _OtpField(
                    controller: _otpController,
                    focusNode: _focusNode,
                    enabled: !state.busy,
                    isError: const {'INVALID_CODE', 'CODE_EXPIRED', 'CODE_ATTEMPTS_EXCEEDED'}
                        .contains(state.errorCode),
                    onChanged: (value) => setState(() => _otp = value),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.reg_expiry,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(fontSize: 12, height: 18, color: secondary),
                  ),
                  RegistrationFeedback(state: state, compactVerification: true, now: _now),
                  if (verifyWaiting)
                    Text(l.reg_wait, style: poppinsStyle(fontSize: 12, color: secondary)),
                  const SizedBox(height: 14),
                  AuthPrimaryButton(
                    label: l.reg_verify,
                    fontSize: 18,
                    enabled: !state.busy && !verifyWaiting && _otp.length == 6,
                    onPressed: () => widget.onVerify(_otp),
                  ),
                  const SizedBox(height: 16),
                  Text(l.reg_no_code, style: poppinsStyle(fontSize: 13, color: secondary)),
                  TextButton(
                    key: const ValueKey('resend_code'),
                    onPressed: !state.busy && !waiting ? () => widget.onResend(null) : null,
                    child: Text(
                      waiting ? l.reg_wait_seconds(secondsLeft) : l.reg_resend,
                      style: poppinsStyle(fontWeight: FontWeight.w600, color: primaryGreen),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 48),
                    child: OutlinedButton(
                      onPressed: widget.onLogin,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryGreen,
                        side: const BorderSide(color: primaryGreen, width: 1.25),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        l.reg_login,
                        textAlign: TextAlign.center,
                        style: poppinsStyle(fontWeight: FontWeight.w600, color: primaryGreen),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 48),
                    child: FilledButton(
                      onPressed: widget.onChangeEmailClick,
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryGreenLight,
                        foregroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SvgIcon('link_mail_official', size: 17),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l.reg_change,
                              textAlign: TextAlign.center,
                              style: poppinsStyle(color: primaryGreen),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.75,
              height: 320,
              child: Image.asset('assets/images/verify_hands_show.png', fit: BoxFit.contain),
            ),
          ],
        ),
        if (state.passwordPrompt)
          AlertDialog(
            title: Text(
              l.reg_resend_dialog_title,
              style: poppinsStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.reg_resend_dialog_copy,
                  style: poppinsStyle(fontSize: 14, color: secondary),
                ),
                const SizedBox(height: 8),
                AuthTextField(
                  key: const ValueKey('resend_password_dialog'),
                  value: widget.passwordDraft(),
                  onChanged: widget.onPasswordChange,
                  placeholder: l.reg_password,
                  enabled: !state.busy,
                  obscure: true,
                ),
                if (state.issue == RegistrationIssue.context)
                  AuthMessage(l.reg_context_error, isError: true),
              ],
            ),
            actions: [
              TextButton(
                onPressed: widget.onDismissPassword,
                child: Text(l.reg_cancel, style: poppinsStyle(color: primaryGreen)),
              ),
              TextButton(
                onPressed: widget.passwordDraft().isNotEmpty && !state.busy
                    ? () => widget.onResend(widget.passwordDraft())
                    : null,
                child: Text(l.reg_resend, style: poppinsStyle(color: primaryGreen)),
              ),
            ],
          ),
      ],
    );
  }
}

/// One native editor owns gestures, selection, cursor and clipboard.
class _OtpField extends StatelessWidget {
  const _OtpField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.isError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final bool isError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final digitHeight = MediaQuery.textScalerOf(context).scale(24);
    final cellHeight = (digitHeight + 24).clamp(64.0, double.infinity);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) {
            final gap = (constraints.maxWidth / 48).clamp(4.0, 8.0);
            final text = controller.text;
            final selection = controller.selection;
            final insertion = selection.extentOffset.clamp(0, text.length);
            final activeIndex = insertion.clamp(0, 5);
            return SizedBox(
              height: cellHeight,
              child: Stack(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: List.generate(6, (index) {
                        final focused = enabled && focusNode.hasFocus && index == activeIndex;
                        final digit = index < text.length ? text[index] : '';
                        final selected = selection.isValid &&
                            index >= selection.start && index < selection.end;
                        return Expanded(
                          child: Container(
                            key: ValueKey('otp_cell_$index'),
                            height: cellHeight,
                            margin: EdgeInsets.symmetric(horizontal: gap / 2),
                            decoration: BoxDecoration(
                              color: focused || selected
                                  ? primaryGreenAccent.withValues(alpha: selected ? 0.18 : 0.05)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isError
                                    ? Theme.of(context).colorScheme.error
                                    : focused || text.length == 6 ? primaryGreen : neutralGrayDark,
                                width: focused || isError ? 1.5 : 1,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  digit,
                                  key: ValueKey('otp_digit_$index'),
                                  style: poppinsStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500,
                                    color: neutralDark,
                                  ),
                                ),
                                if (focused && selection.isCollapsed)
                                  Transform.translate(
                                    offset: Offset(digit.isEmpty ? 0 : (insertion == 6 ? digitHeight / 3 : -digitHeight / 3), 0),
                                    child: SizedBox(
                                      key: const ValueKey('otp_cursor'),
                                      width: 2,
                                      height: digitHeight,
                                      child: const ColoredBox(color: primaryGreen),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  Positioned.fill(
                    child: TextField(
                      key: const ValueKey('verification_otp'),
                      controller: controller,
                      focusNode: focusNode,
                      enabled: enabled,
                      keyboardType: const TextInputType.numberWithOptions(),
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      onChanged: onChanged,
                      showCursor: false,
                      style: TextStyle(
                        color: Colors.transparent,
                        letterSpacing: constraints.maxWidth / 6 - 11,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                        labelText: l.reg_otp_label,
                        labelStyle: const TextStyle(color: Colors.transparent),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
