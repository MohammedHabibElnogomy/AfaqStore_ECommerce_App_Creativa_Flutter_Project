// lib/features/onboarding/views/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/main_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/shared_prefs_helper.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/views/login_screen.dart';

class _OnboardingPageData {
  final String imageAsset;
  final String stepLabel;
  final String title;
  final String subtitle;

  const _OnboardingPageData({
    required this.imageAsset,
    required this.stepLabel,
    required this.title,
    required this.subtitle,
  });
}

/// Three-page onboarding matching `newui/onboarding_noire`.
/// When [goToMainShell] is true (e.g. shown right after login), finishing
/// navigates into [MainShell]; otherwise it navigates to [LoginScreen].
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.goToMainShell = false,
  });

  final bool goToMainShell;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      imageAsset: 'assets/images/onboarding_1.png',
      stepLabel: 'STEP 01 OF 03',
      title: AppStrings.onboarding1Title,
      subtitle: AppStrings.onboarding1Subtitle,
    ),
    _OnboardingPageData(
      imageAsset: 'assets/images/onboarding_2.png',
      stepLabel: 'STEP 02 OF 03',
      title: AppStrings.onboarding2Title,
      subtitle: AppStrings.onboarding2Subtitle,
    ),
    _OnboardingPageData(
      imageAsset: 'assets/images/onboarding_3.png',
      stepLabel: 'STEP 03 OF 03',
      title: AppStrings.onboarding3Title,
      subtitle: AppStrings.onboarding3Subtitle,
    ),
  ];

  void _goToNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await SharedPrefsHelper.markOnboardingSeen();
    if (!mounted) return;
    final target =
        widget.goToMainShell ? const MainShell() : const LoginScreen();
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => target,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: 80,
            right: -80,
            size: 280,
            color: AppColors.violet,
            opacity: 0.16,
          ),
          const NoireAmbientGlow(
            top: 220,
            left: -90,
            right: null,
            size: 220,
            color: AppColors.coral,
            opacity: 0.12,
          ),
          SafeArea(
            child: Column(
              children: [
                // ─── Top Bar ────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                  child: Row(
                    children: [
                      const NoireBrandLogo(size: 36, borderRadius: 10),
                      const SizedBox(width: 10),
                      Text(
                        AppStrings.appName,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _finish,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.accentTextOf(context),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          AppStrings.skip,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Slide Content ──────────────────────────────────────────
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final imageSize =
                              (constraints.maxWidth - 64).clamp(180.0, 290.0);
                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 12),
                                  // Framed Rounded Square Hero Image Card
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardOf(context),
                                      borderRadius: BorderRadius.circular(28),
                                      border: Border.all(
                                        color: AppColors.borderOf(context),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.violet.withValues(
                                            alpha: AppColors.isDark(context)
                                                ? 0.22
                                                : 0.10,
                                          ),
                                          blurRadius: 36,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.asset(
                                        page.imageAsset,
                                        width: imageSize,
                                        height: imageSize,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 28),

                                  // Step Pill Badge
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
                                      page.stepLabel,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.9,
                                        color: AppColors.accentTextOf(context),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // Title
                                  Text(
                                    page.title,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.outfit(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.4,
                                      height: 1.2,
                                      color: AppColors.textOf(context),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Subtitle
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 340),
                                    child: Text(
                                      page.subtitle,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 14,
                                        height: 1.5,
                                        color: AppColors.mutedOf(context),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // ─── Bottom Controls ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  child: Column(
                    children: [
                      // Expanding coral→violet dot indicator
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 26 : 7,
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: active ? AppColors.brandGradient : null,
                              color: active
                                  ? null
                                  : AppColors.borderOf(context),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        label: isLast
                            ? (widget.goToMainShell
                                ? AppStrings.getStarted
                                : AppStrings.continueToSignIn)
                            : AppStrings.next,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: _goToNext,
                      ),
                    ],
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
