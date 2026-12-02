import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/auth_repository.dart';
import 'auth_layout.dart';

class StartupConnectionScreen extends StatelessWidget {
  const StartupConnectionScreen({
    super.key,
    required this.problem,
    required this.onRetry,
  });

  final AuthProblem? problem;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return AuthViewport(
      children: [
        HeaderShape(
          clipper: const CurvedHeaderClipper(),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              32 + MediaQuery.paddingOf(context).top,
              16,
              32,
            ),
            color: primaryGreenAccent,
            child: Text(
              'ANITEC',
              textAlign: TextAlign.center,
              style: poppinsStyle(
                fontSize: 42,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(height: (width * .1375).clamp(0.0, 48.0)),
        SvgIcon('startup_cloud_server', size: (width * .375).clamp(0.0, 156.0)),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            children: [
              Text(
                problem == null ? l.startup_title : l.startup_error_title,
                textAlign: TextAlign.center,
                style: poppinsStyle(
                  fontSize: 20,
                  height: 26,
                  fontWeight: FontWeight.w600,
                  color: startupGreen,
                ),
              ),
              const SizedBox(height: 18),
              _copy(switch (problem) {
                null => l.startup_connecting,
                AuthProblem.network => l.startup_network_error,
                _ => l.startup_server_error,
              }),
              const SizedBox(height: 18),
              if (problem == null) ...[
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: primaryGreenAccent,
                    backgroundColor: startupMint,
                  ),
                ),
                const SizedBox(height: 18),
                _copy(l.startup_cold_hint),
                const SizedBox(height: 18),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: startupMint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l.startup_thanks,
                      textAlign: TextAlign.center,
                      style: poppinsStyle(
                        fontSize: 13,
                        height: 19,
                        color: startupGreen,
                      ),
                    ),
                  ),
                ),
              ] else
                FilledButton(
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(
                    backgroundColor: startupGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    l.ls_retry,
                    style: poppinsStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              const SizedBox(height: 34),
              Text(
                l.startup_footer,
                textAlign: TextAlign.center,
                style: poppinsStyle(
                  fontSize: 12,
                  height: 18,
                  color: startupText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _copy(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: poppinsStyle(fontSize: 14, height: 20, color: startupText),
  );
}
