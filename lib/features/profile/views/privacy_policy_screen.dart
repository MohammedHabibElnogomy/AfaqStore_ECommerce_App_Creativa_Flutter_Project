// lib/features/profile/views/privacy_policy_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/noire_widgets.dart';

/// Privacy Policy screen matching `newui/privacy_policy_noire`.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: -90,
            right: -60,
            size: 240,
            color: AppColors.violet,
            opacity: 0.18,
          ),
          SafeArea(
            child: Column(
              children: [
                const NoireHeader(title: 'Privacy Policy'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardOf(context),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.borderOf(context),
                            ),
                          ),
                          child: Text(
                            'Last updated: Dec 2026',
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _PolicyCard(
                          title: '1. Information We Collect',
                          content:
                              'We collect account details you provide directly, including your name, email address, shipping addresses, and order preferences to fulfill purchases reliably.',
                        ),
                        const SizedBox(height: 12),
                        const _PolicyCard(
                          title: '2. How We Use Your Data',
                          content:
                              'Your information is used to process orders, send delivery updates, personalize product recommendations, and provide customer support.',
                        ),
                        const SizedBox(height: 12),
                        const _PolicyCard(
                          title: '3. Payment & Security',
                          content:
                              'We use token-based authentication and encrypted protocols in transit. ${AppStrings.appName} never stores raw card numbers on local devices or unencrypted servers.',
                        ),
                        const SizedBox(height: 12),
                        const _PolicyCard(
                          title: '4. Your Privacy Rights',
                          content:
                              'You may request a copy of your data, update account details, or delete your ${AppStrings.appName} profile at any time through our support team.',
                        ),
                        const SizedBox(height: 16),
                        NoireCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 16,
                          child: Row(
                            children: [
                              Icon(Icons.shield_outlined, color: accent),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Your privacy and data security are our top priority.',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({
    required this.title,
    required this.content,
  });

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return NoireCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textOf(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
