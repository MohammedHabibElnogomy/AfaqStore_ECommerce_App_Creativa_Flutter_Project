// lib/features/profile/views/about_us_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import 'contact_us_screen.dart';

/// About Us screen matching `newui/about_us_noire`.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: -80,
            right: -60,
            size: 260,
            color: AppColors.violet,
            opacity: 0.20,
          ),
          const NoireAmbientGlow(
            top: 20,
            left: -80,
            right: null,
            size: 220,
            color: AppColors.coral,
            opacity: 0.14,
          ),
          SafeArea(
            child: Column(
              children: [
                const NoireHeader(title: 'About Us'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: Column(
                      children: [
                        const NoireBrandLogo(size: 88, borderRadius: 22),
                        const SizedBox(height: 22),
                        Text(
                          'Curated Gear, Delivered Fast',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: AppColors.textOf(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 340),
                          child: Text(
                            '${AppStrings.appName} brings together curated audio, precision wearables, and everyday essentials in one streamlined shopping experience built with Flutter and BLoC.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 14,
                              height: 1.55,
                              color: muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 3-Column Highlights Row
                        Row(
                          children: [
                            Expanded(
                              child: _HighlightCard(
                                value: '50K+',
                                label: 'Customers',
                                valueColor: AppColors.textOf(context),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: _HighlightCard(
                                value: '4.9',
                                label: 'App Rating',
                                valueColor: AppColors.star,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _HighlightCard(
                                value: '2-Day',
                                label: 'Express',
                                valueColor: accent,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Value Props Grouped Card
                        NoireCard(
                          padding: const EdgeInsets.all(18),
                          borderRadius: 20,
                          child: Column(
                            children: [
                              _ValueRow(
                                icon: Icons.verified_outlined,
                                title: 'Authenticity Guaranteed',
                                subtitle:
                                    'Every product is sourced directly from trusted brands with full quality verification.',
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: Divider(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              _ValueRow(
                                icon: Icons.support_agent_rounded,
                                title: '24/7 Customer Care',
                                subtitle:
                                    'Real specialists ready to help with sizing, returns, and order tracking.',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        CustomButton(
                          label: 'Contact Our Team',
                          trailingIcon: Icons.arrow_forward_rounded,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ContactUsScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '${AppStrings.appVersion} · Built with Flutter',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 12,
                            color: muted,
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

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return NoireCard(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      borderRadius: 16,
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 11.5,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppColors.accentTextOf(context)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOf(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
