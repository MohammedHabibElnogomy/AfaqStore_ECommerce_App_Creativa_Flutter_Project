// lib/features/onboarding/views/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/main_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/shared_prefs_helper.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../auth/views/login_screen.dart';
import '../../auth/views/otp_verification_screen.dart';
import 'onboarding_screen.dart';

/// Animated splash screen matching `newui/splash_screen_noire`.
/// Startup routing logic is unchanged:
/// - First launch -> Onboarding
/// - Returning logged-out user -> Login
/// - Returning logged-in user -> MainShell
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _textController;
  late final AnimationController _progressController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  bool _hasTriggeredNavigation = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeIn),
      ),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _textFade = CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOut,
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    _logoController.forward().then((_) {
      if (mounted) _textController.forward();
    });

    Future.delayed(const Duration(milliseconds: 2600), _navigate);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _navigate() {
    if (!mounted || _hasTriggeredNavigation) return;
    _hasTriggeredNavigation = true;
    context.read<AuthCubit>().checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthAuthenticated) {
          Navigator.of(context).pushReplacement(_fadeRoute(const MainShell()));
        } else if (state is AuthEmailVerificationRequired) {
          Navigator.of(context).pushReplacement(
            _fadeRoute(
              OtpVerificationScreen(email: state.email),
            ),
          );
        } else if (state is AuthUnauthenticated) {
          final target = SharedPrefsHelper.hasSeenOnboarding
              ? const LoginScreen()
              : const OnboardingScreen();
          Navigator.of(context).pushReplacement(_fadeRoute(target));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgOf(context),
        body: Stack(
          children: [
            // Soft centered ambient coral-violet glow
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: const Alignment(0, -0.22),
                  child: Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.violet
                              .withValues(alpha: isDark ? 0.24 : 0.10),
                          AppColors.coral
                              .withValues(alpha: isDark ? 0.10 : 0.04),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.48, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                child: Column(
                  children: [
                    const Spacer(),

                    // Centered Brand Mark
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: const NoireBrandLogo(size: 112, borderRadius: 26),
                      ),
                    ),

                    const SizedBox(height: 24),

                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            Text(
                              AppStrings.appName,
                              style: GoogleFonts.outfit(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: AppColors.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppStrings.appTagline,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.mutedOf(context),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Coral→Violet Progress Bar
                            SizedBox(
                              width: 156,
                              height: 5,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: Stack(
                                  children: [
                                    Container(
                                      color: AppColors.cardHighOf(context),
                                    ),
                                    AnimatedBuilder(
                                      animation: _progressController,
                                      builder: (_, __) {
                                        return FractionallySizedBox(
                                          widthFactor:
                                              _progressController.value.clamp(0.18, 1.0),
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              gradient: AppColors.brandGradient,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Bottom CTA + Version (auto-navigates after 2.6s or immediately on tap)
                    FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          CustomButton(
                            label: AppStrings.getStarted,
                            trailingIcon: Icons.arrow_forward_rounded,
                            onPressed: _navigate,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            AppStrings.appVersion,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 12,
                              color: AppColors.mutedOf(context)
                                  .withValues(alpha: 0.75),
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
    );
  }

  PageRoute _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 450),
    );
  }
}
