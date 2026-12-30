// lib/features/auth/views/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/main_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/shared_prefs_helper.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../onboarding/views/onboarding_screen.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'otp_verification_screen.dart';
import 'register_screen.dart';

/// Login screen matching `newui/login_noire` connected to the Auth API.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    }
  }

  void _showSocialUnavailable(String provider) {
    showNoireSnackBar(
      context,
      '$provider sign-in is not yet connected. Please sign in with email.',
      icon: Icons.info_outline_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          if (state is AuthEmailVerificationRequired) {
            showNoireSnackBar(
              context,
              AppStrings.verificationEmailPending,
              icon: Icons.mark_email_read_outlined,
              duration: const Duration(seconds: 3),
            );
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(email: state.email),
              ),
            );
          } else if (state is AuthAuthenticated) {
            final target = SharedPrefsHelper.hasSeenOnboarding
                ? const MainShell()
                : const OnboardingScreen(goToMainShell: true);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => target),
              (route) => false,
            );
          } else if (state is AuthError) {
            showNoireSnackBar(context, state.message, isError: true);
          }
        },
        child: Stack(
          children: [
            const NoireAmbientGlow(
              top: -80,
              right: -70,
              size: 260,
              color: AppColors.violet,
              opacity: 0.20,
            ),
            const NoireAmbientGlow(
              top: -40,
              left: -80,
              right: null,
              size: 220,
              color: AppColors.coral,
              opacity: 0.14,
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      24,
                      20,
                      MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 48,
                      ),
                      child: IntrinsicHeight(
                        child: FadeTransition(
                          opacity: _fadeAnim,
                          child: SlideTransition(
                            position: _slideAnim,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  const SizedBox(height: 18),

                                  // Centered Brand Logo
                                  const NoireBrandLogo(
                                      size: 76, borderRadius: 20),

                                  const SizedBox(height: 20),

                                  // Heading
                                  Text(
                                    AppStrings.welcomeBack,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.outfit(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.4,
                                      color: AppColors.textOf(context),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    AppStrings.loginSubtitle,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 14,
                                      color: muted,
                                    ),
                                  ),

                                  const SizedBox(height: 40),

                                  // Email
                                  CustomTextField(
                                    controller: _emailController,
                                    label: AppStrings.emailLabel,
                                    hint: AppStrings.emailHint,
                                    prefixIcon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return AppStrings.fieldRequired;
                                      }
                                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                          .hasMatch(val.trim())) {
                                        return AppStrings.invalidEmail;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 18),

                                  // Password
                                  CustomTextField(
                                    controller: _passwordController,
                                    label: AppStrings.passwordLabel,
                                    hint: AppStrings.passwordHint,
                                    prefixIcon: Icons.lock_outline_rounded,
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _onLoginPressed(),
                                    labelTrailing: GestureDetector(
                                      onTap: () {
                                        showNoireSnackBar(
                                          context,
                                          'Password reset is not connected yet.',
                                          icon: Icons.info_outline_rounded,
                                        );
                                      },
                                      child: Text(
                                        AppStrings.forgotPassword,
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return AppStrings.fieldRequired;
                                      }
                                      if (val.length < 6) {
                                        return AppStrings.passwordTooShort;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 24),

                                  // Sign In CTA
                                  BlocBuilder<AuthCubit, AuthState>(
                                    builder: (context, state) {
                                      return CustomButton(
                                        label: AppStrings.login,
                                        trailingIcon: Icons.arrow_forward_rounded,
                                        onPressed: _onLoginPressed,
                                        isLoading: state is AuthLoading,
                                      );
                                    },
                                  ),

                                  const SizedBox(height: 24),

                                  // Divider
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: AppColors.borderOf(context),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        child: Text(
                                          AppStrings.orContinueWith,
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 12,
                                            color: muted,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: AppColors.borderOf(context),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 18),

                                  // Social Buttons (UI-only, no fake auth)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SocialAuthButton(
                                          icon: Icons.account_circle_outlined,
                                          label: 'Google',
                                          onTap: () =>
                                              _showSocialUnavailable('Google'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _SocialAuthButton(
                                          icon: Icons.phone_iphone_rounded,
                                          label: 'Apple',
                                          onTap: () =>
                                              _showSocialUnavailable('Apple'),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Spacer(),
                                  const SizedBox(height: 28),

                                  // Register Link
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      Text(
                                        AppStrings.dontHaveAccount,
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 14,
                                          color: muted,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const RegisterScreen(),
                                          ),
                                        ),
                                        child: Text(
                                          AppStrings.signUp,
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialAuthButton extends StatelessWidget {
  const _SocialAuthButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardOf(context),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: AppColors.accentTextOf(context)),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
