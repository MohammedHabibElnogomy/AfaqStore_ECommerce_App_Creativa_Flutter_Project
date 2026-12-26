// lib/features/auth/views/register_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/main_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../profile/views/privacy_policy_screen.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'otp_verification_screen.dart';

/// Registration screen matching `newui/register_noire`.
/// Connected to `POST /api/auth/register` followed by OTP verification.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _agreedToTerms = true; // Visual-only; does not alter existing validation rules.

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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegisterPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().register(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            displayName: _nameController.text.trim(),
          );
    }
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
              AppStrings.verificationEmailSent,
              icon: Icons.mark_email_read_outlined,
              duration: const Duration(seconds: 3),
            );
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(email: state.email),
              ),
            );
          } else if (state is AuthAuthenticated) {
            showNoireSnackBar(
              context,
              'Account created successfully!',
              duration: const Duration(seconds: 3),
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainShell()),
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
              right: -60,
              size: 260,
              color: AppColors.violet,
              opacity: 0.20,
            ),
            const NoireAmbientGlow(
              top: -40,
              left: -80,
              right: null,
              size: 210,
              color: AppColors.coral,
              opacity: 0.14,
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      12,
                      20,
                      MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 36,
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
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: NoireCircleIconButton(
                                      icon: Icons.arrow_back_rounded,
                                      size: 40,
                                      iconSize: 19,
                                      onTap: () => Navigator.of(context).pop(),
                                    ),
                                  ),

                                  const NoireBrandLogo(
                                      size: 68, borderRadius: 18),
                                  const SizedBox(height: 16),

                                  Text(
                                    AppStrings.createAccount,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.outfit(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.4,
                                      color: AppColors.textOf(context),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    AppStrings.registerSubtitle,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 13.5,
                                      color: muted,
                                    ),
                                  ),

                                  const SizedBox(height: 28),

                                  CustomTextField(
                                    controller: _nameController,
                                    label: AppStrings.fullNameLabel,
                                    hint: AppStrings.fullNameHint,
                                    prefixIcon: Icons.person_outline_rounded,
                                    keyboardType: TextInputType.name,
                                    textInputAction: TextInputAction.next,
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return AppStrings.fieldRequired;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),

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
                                  const SizedBox(height: 14),

                                  CustomTextField(
                                    controller: _passwordController,
                                    label: AppStrings.passwordLabel,
                                    hint: AppStrings.passwordHint,
                                    prefixIcon: Icons.lock_outline_rounded,
                                    isPassword: true,
                                    textInputAction: TextInputAction.next,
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
                                  const SizedBox(height: 14),

                                  CustomTextField(
                                    controller: _confirmPasswordController,
                                    label: AppStrings.confirmPasswordLabel,
                                    hint: AppStrings.confirmPasswordHint,
                                    prefixIcon: Icons.verified_user_outlined,
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) =>
                                        _onRegisterPressed(),
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return AppStrings.fieldRequired;
                                      }
                                      if (val != _passwordController.text) {
                                        return AppStrings.passwordMismatch;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 14),

                                  // Terms & Privacy visual checkbox (UI-only)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: Checkbox(
                                          value: _agreedToTerms,
                                          activeColor: AppColors.primary,
                                          side: BorderSide(
                                            color: AppColors.borderOf(context),
                                            width: 1.5,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                          ),
                                          onChanged: (v) => setState(
                                            () => _agreedToTerms = v ?? true,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Text(
                                              'I agree to the ',
                                              style: GoogleFonts.hankenGrotesk(
                                                fontSize: 12,
                                                color: muted,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => Navigator.of(context)
                                                  .push(MaterialPageRoute(
                                                builder: (_) =>
                                                    const PrivacyPolicyScreen(),
                                              )),
                                              child: Text(
                                                'Terms of Service',
                                                style:
                                                    GoogleFonts.hankenGrotesk(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: accent,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              ' and ',
                                              style: GoogleFonts.hankenGrotesk(
                                                fontSize: 12,
                                                color: muted,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => Navigator.of(context)
                                                  .push(MaterialPageRoute(
                                                builder: (_) =>
                                                    const PrivacyPolicyScreen(),
                                              )),
                                              child: Text(
                                                'Privacy Policy',
                                                style:
                                                    GoogleFonts.hankenGrotesk(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: accent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 22),

                                  BlocBuilder<AuthCubit, AuthState>(
                                    builder: (context, state) {
                                      return CustomButton(
                                        label: AppStrings.register,
                                        trailingIcon:
                                            Icons.arrow_forward_rounded,
                                        onPressed: _onRegisterPressed,
                                        isLoading: state is AuthLoading,
                                      );
                                    },
                                  ),

                                  const Spacer(),
                                  const SizedBox(height: 24),

                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      Text(
                                        AppStrings.alreadyHaveAccount,
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 14,
                                          color: muted,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                        child: Text(
                                          AppStrings.signIn,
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
