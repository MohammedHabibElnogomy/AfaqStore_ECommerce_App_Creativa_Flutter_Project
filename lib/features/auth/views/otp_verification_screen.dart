// lib/features/auth/views/otp_verification_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/main_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/shared_prefs_helper.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../onboarding/views/onboarding_screen.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'login_screen.dart';

/// 4-digit OTP Verification screen matching `newui/otp` Noire Coral-Violet design.
/// Connected to `POST /api/auth/verify-email` and `POST /api/auth/resend-otp`.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.otpLength = 6,
  });

  final String email;

  /// Number of OTP digit boxes. Matches `newui/otp` (4 digits by default).
  final int otpLength;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const int _resendCooldownSeconds = 45;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  Timer? _countdownTimer;
  int _secondsRemaining = _resendCooldownSeconds;
  bool _hasError = false;
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(
      widget.otpLength,
      (index) => FocusNode(
        onKeyEvent: (node, event) => _handleKeyEvent(index, event),
      ),
    );
    for (final node in _focusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      setState(() => _hasError = false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    setState(() => _secondsRemaining = _resendCooldownSeconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  String get _currentOtp => _controllers.map((c) => c.text.trim()).join();

  void _onDigitChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length > 1) {
      // Handle pasting the full code into any box.
      for (int i = 0; i < widget.otpLength; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length.clamp(0, widget.otpLength - 1);
      _focusNodes[nextIndex].requestFocus();
      setState(() => _hasError = false);
      return;
    }

    if (digits != value) {
      _controllers[index].text = digits;
      _controllers[index].selection =
          TextSelection.collapsed(offset: digits.length);
    }

    if (digits.isNotEmpty && index < widget.otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (digits.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    if (_hasError) {
      setState(() => _hasError = false);
    } else {
      setState(() {});
    }
  }

  Future<void> _onVerifyPressed() async {
    FocusScope.of(context).unfocus();
    final code = _currentOtp;
    if (code.length != widget.otpLength) {
      setState(() => _hasError = true);
      showNoireSnackBar(
        context,
        'Please enter all ${widget.otpLength} digits of the verification code.',
        isError: true,
      );
      return;
    }

    final ok = await context.read<AuthCubit>().verifyEmailOtp(
          email: widget.email,
          otp: code,
        );
    if (!ok && mounted) {
      setState(() => _hasError = true);
    }
  }

  Future<void> _onResendPressed() async {
    if (_secondsRemaining > 0) return;
    final sent = await context.read<AuthCubit>().resendOtp(email: widget.email);
    if (sent && mounted) {
      for (final controller in _controllers) {
        controller.clear();
      }
      setState(() => _hasError = false);
      _focusNodes.first.requestFocus();
      _startCountdown();
      showNoireSnackBar(
        context,
        AppStrings.otpResentSuccess,
        icon: Icons.mark_email_read_outlined,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void _onBackOrChangeEmail() {
    if (_isLeaving) return;
    _isLeaving = true;
    _countdownTimer?.cancel();
    context.read<AuthCubit>().cancelPendingVerification();

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  String _formatTimer(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);
    final textPrimary = AppColors.textOf(context);
    final danger = AppColors.dangerTextOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBackOrChangeEmail();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgOf(context),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (_isLeaving) return;
            if (state is AuthAuthenticated) {
              _isLeaving = true;
              _countdownTimer?.cancel();
              showNoireSnackBar(
                context,
                AppStrings.emailVerifiedSuccess,
                duration: const Duration(seconds: 3),
              );
              final target = SharedPrefsHelper.hasSeenOnboarding
                  ? const MainShell()
                  : const OnboardingScreen(goToMainShell: true);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => target),
                (route) => false,
              );
            } else if (state is AuthEmailVerified) {
              _isLeaving = true;
              _countdownTimer?.cancel();
              showNoireSnackBar(
                context,
                AppStrings.emailVerifiedSignIn,
                duration: const Duration(seconds: 3),
              );
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            } else if (state is AuthError) {
              showNoireSnackBar(context, state.message, isError: true);
            }
          },
          builder: (context, state) {
            final verificationState =
                state is AuthEmailVerificationRequired ? state : null;
            final displayEmail =
                (verificationState?.email.isNotEmpty ?? false)
                    ? verificationState!.email
                    : widget.email;
            final isVerifying = verificationState?.isVerifying ?? false;
            final isResending = verificationState?.isResending ?? false;

            return Stack(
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
                          16,
                          20,
                          16,
                          MediaQuery.of(context).viewInsets.bottom + 24,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 44,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                // Top Back Bar (matches `newui/otp` header)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    NoireCircleIconButton(
                                      icon: Icons.arrow_back_rounded,
                                      size: 40,
                                      iconSize: 19,
                                      onTap: _onBackOrChangeEmail,
                                    ),
                                    Text(
                                      AppStrings.verificationHeader,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.9,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(width: 40),
                                  ],
                                ),

                                const Spacer(),

                                // Brand Logo (w-20 h-20 rounded-xl)
                                const NoireBrandLogo(
                                  size: 80,
                                  borderRadius: 24,
                                ),
                                const SizedBox(height: 24),

                                // Title & Subtitle
                                Text(
                                  AppStrings.verifyYourEmail,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.4,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 320),
                                  child: Text.rich(
                                    TextSpan(
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: muted,
                                        height: 1.45,
                                      ),
                                      children: [
                                        TextSpan(
                                          text:
                                              'Enter the ${widget.otpLength}-digit code sent to ',
                                        ),
                                        TextSpan(
                                          text: displayEmail,
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),

                                const SizedBox(height: 28),

                                // Numeric OTP Boxes (matches `newui/otp` grid)
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: widget.otpLength <= 4 ? 280 : 340,
                                  ),
                                  child: Row(
                                    children: [
                                      for (int i = 0;
                                          i < widget.otpLength;
                                          i++) ...[
                                        Expanded(
                                          child: _OtpDigitBox(
                                            controller: _controllers[i],
                                            focusNode: _focusNodes[i],
                                            hasError: _hasError,
                                            accentColor: accent,
                                            dangerColor: danger,
                                            onChanged: (val) =>
                                                _onDigitChanged(i, val),
                                          ),
                                        ),
                                        if (i < widget.otpLength - 1)
                                          SizedBox(
                                            width:
                                                widget.otpLength <= 4 ? 12 : 8,
                                          ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Resend Countdown / Action
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      AppStrings.didntReceiveCode,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12.5,
                                        color: muted,
                                      ),
                                    ),
                                    if (isResending)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 4),
                                        child: SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              accent,
                                            ),
                                          ),
                                        ),
                                      )
                                    else if (_secondsRemaining > 0)
                                      Text(
                                        'Resend in ${_formatTimer(_secondsRemaining)}',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: accent,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      )
                                    else
                                      GestureDetector(
                                        onTap: _onResendPressed,
                                        child: Text(
                                          AppStrings.resendCode,
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: accent,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: accent,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 24),

                                // Verify & Continue CTA (matches `newui/otp`)
                                CustomButton(
                                  label: AppStrings.verifyAndContinue,
                                  trailingIcon:
                                      Icons.check_circle_outline_rounded,
                                  isLoading: isVerifying,
                                  onPressed:
                                      isResending ? null : _onVerifyPressed,
                                ),

                                const Spacer(),
                                const SizedBox(height: 24),

                                // Bottom Change Email link
                                TextButton(
                                  onPressed: _onBackOrChangeEmail,
                                  child: Text(
                                    AppStrings.changeEmailAddress,
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  const _OtpDigitBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.accentColor,
    required this.dangerColor,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final Color accentColor;
  final Color dangerColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isFilled = controller.text.isNotEmpty;
    final isFocused = focusNode.hasFocus;

    final borderColor = hasError
        ? dangerColor
        : (isFocused || isFilled)
            ? accentColor
            : AppColors.borderOf(context);

    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: AppColors.cardOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isFocused ? 1.5 : 1.0,
          ),
        ),
        alignment: Alignment.center,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          cursorColor: accentColor,
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textOf(context),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: onChanged,
          decoration: InputDecoration(
            isCollapsed: true,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.zero,
            hintText: '•',
            hintStyle: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
