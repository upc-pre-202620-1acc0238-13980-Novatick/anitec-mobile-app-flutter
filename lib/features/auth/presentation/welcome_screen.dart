import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import 'auth_layout.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onNavigateToLogin,
    required this.onNavigateToRegister,
  });

  final VoidCallback onNavigateToLogin;
  final VoidCallback onNavigateToRegister;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AuthViewport(
      children: [
        Column(
          children: [
            HeaderShape(
              clipper: const CurvedHeaderClipper(),
              child: Container(
                width: double.infinity,
                color: primaryGreenAccent,
                padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                  child: Text(
                    'ANITEC',
                    textAlign: TextAlign.center,
                    style: poppinsStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    l.welcome_heading,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(
                      fontSize: 28,
                      height: 34,
                      fontWeight: FontWeight.w600,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 345),
                      child: FractionallySizedBox(
                        widthFactor: 0.92,
                        child: SizedBox(
                          height: 320,
                          child: SvgIcon('welcome_all_animal_folders', width: double.infinity, height: 320),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.welcome_description,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(fontSize: 18, height: 25),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: 20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: onNavigateToLogin,
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryGreenAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        l.welcome_sign_in,
                        style: poppinsStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: onNavigateToRegister,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGreenAccent,
                        side: const BorderSide(color: primaryGreenAccent, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        l.welcome_register,
                        style: poppinsStyle(fontSize: 20, fontWeight: FontWeight.w600, color: primaryGreenAccent),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FractionallySizedBox(
                    widthFactor: 0.95,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: primaryGreenAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
