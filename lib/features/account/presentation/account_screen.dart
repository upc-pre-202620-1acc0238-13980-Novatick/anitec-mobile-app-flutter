import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/presentation/livestock_visuals.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.name,
    required this.email,
    required this.role,
    required this.onLogout,
  });

  final String name;
  final String email;
  final Role role;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 24 + top, color: primaryGreenAccent),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 28),
                  Text(
                    l.lk_profile,
                    style: poppinsStyle(fontSize: 24, fontWeight: FontWeight.w700, color: primaryGreen),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.acct_sub,
                    style: poppinsStyle(fontSize: 13, fontWeight: FontWeight.w500, color: neutralSlate),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: primaryGreenAccent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              alignment: Alignment.center,
                              child: Text(
                                livestockInitials(name, ''),
                                style: poppinsStyle(fontSize: 28, fontWeight: FontWeight.w700, color: primaryGreen),
                              ),
                            ),
                            Positioned(
                              right: -4,
                              bottom: -4,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(color: Color(0xFF81E29D), shape: BoxShape.circle),
                                alignment: Alignment.center,
                                child: const SvgIcon('ic_edit', size: 16, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: poppinsStyle(fontSize: 15, height: 20, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: poppinsStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  role == Role.VETERINARIO ? l.lk_veterinarian_role : l.lk_farmer_role,
                                  style: poppinsStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.acct_account,
                    style: poppinsStyle(fontSize: 14, fontWeight: FontWeight.w700, color: neutralDark),
                  ),
                  const SizedBox(height: 6),
                  ProfileOptionCard(icon: 'link_subscription_official', title: l.acct_plan, subtitle: l.acct_plan_sub),
                  const SizedBox(height: 10),
                  ProfileOptionCard(icon: 'ic_edit', title: l.acct_edit, subtitle: l.acct_edit_sub),
                  const SizedBox(height: 16),
                  Text(
                    l.acct_preferences,
                    style: poppinsStyle(fontSize: 14, fontWeight: FontWeight.w700, color: neutralDark),
                  ),
                  const SizedBox(height: 6),
                  ProfileOptionCard(
                    icon: 'ic_bell',
                    title: l.acct_notifications,
                    subtitle: l.acct_notifications_sub,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.acct_legal,
                    style: poppinsStyle(fontSize: 14, fontWeight: FontWeight.w700, color: neutralDark),
                  ),
                  const SizedBox(height: 6),
                  ProfileOptionCard(icon: 'ic_headphones', title: l.acct_help, subtitle: l.acct_help_sub),
                  const SizedBox(height: 10),
                  ProfileOptionCard(icon: 'ic_document', title: l.acct_terms, subtitle: l.acct_terms_sub),
                  const SizedBox(height: 10),
                  ProfileOptionCard(icon: 'ic_lock', title: l.acct_privacy, subtitle: l.acct_privacy_sub),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    key: const ValueKey('account_logout'),
                    onPressed: onLogout,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      side: const BorderSide(color: Color(0xFFEF5350), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SvgIcon('ic_logout', size: 20, color: Color(0xFFEF5350)),
                        const SizedBox(width: 8),
                        Text(
                          l.lk_logout,
                          style: poppinsStyle(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFFEF5350)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileOptionCard extends StatelessWidget {
  const ProfileOptionCard({super.key, required this.icon, required this.title, required this.subtitle});

  final String icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final raw = icon == 'link_subscription_official';
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: dividerGray),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: primaryGreenLight, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: SvgIcon(icon, size: 20, color: raw ? null : primaryGreenAccent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: poppinsStyle(fontSize: 11, fontWeight: FontWeight.w700, color: neutralDark),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: poppinsStyle(fontSize: 9, fontWeight: FontWeight.w500, color: neutralSlate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

