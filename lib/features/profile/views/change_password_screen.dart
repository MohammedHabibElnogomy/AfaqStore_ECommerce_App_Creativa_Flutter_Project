// lib/features/profile/views/change_password_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';

/// Change Password screen matching `newui/change_password_noire`,
/// connected to `POST /api/auth/change-password`.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _newController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _newController.text.length >= 8;
  bool get _hasUpperAndNumber =>
      RegExp(r'[A-Z]').hasMatch(_newController.text) &&
      RegExp(r'\d').hasMatch(_newController.text);
  bool get _hasSpecialChar =>
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(_newController.text);

  Future<void> _onUpdatePassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final error = await context.read<AuthCubit>().changePassword(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
          confirmNewPassword: _confirmController.text,
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error == null) {
      showNoireSnackBar(context, 'Password updated successfully.');
      Navigator.of(context).pop();
    } else {
      showNoireSnackBar(context, error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);
    final textPrimary = AppColors.textOf(context);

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
            top: -40,
            left: -80,
            right: null,
            size: 210,
            color: AppColors.coral,
            opacity: 0.14,
          ),
          SafeArea(
            child: Column(
              children: [
                const NoireHeader(title: 'Change Password'),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        // Security Info Card
                        NoireCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 18,
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  gradient: AppColors.brandGradientDiagonal,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.lock_reset_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Keep your account secure',
                                      style: GoogleFonts.outfit(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Your new password must be different from previously used passwords.',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12.5,
                                        color: muted,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Password Fields Card
                        NoireCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 18,
                          child: Column(
                            children: [
                              CustomTextField(
                                controller: _currentController,
                                label: 'Current Password',
                                hint: 'Enter current password',
                                prefixIcon: Icons.lock_outline_rounded,
                                isPassword: true,
                                textInputAction: TextInputAction.next,
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Current password is required'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              CustomTextField(
                                controller: _newController,
                                label: 'New Password',
                                hint: 'Enter new password',
                                prefixIcon: Icons.lock_outline_rounded,
                                isPassword: true,
                                textInputAction: TextInputAction.next,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'New password is required';
                                  }
                                  if (v.length < 8) {
                                    return 'Password must be at least 8 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              CustomTextField(
                                controller: _confirmController,
                                label: 'Confirm New Password',
                                hint: 'Re-enter new password',
                                prefixIcon: Icons.verified_user_outlined,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _onUpdatePassword(),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please confirm your new password';
                                  }
                                  if (v != _newController.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Password Requirements Card
                        NoireCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Password Requirements',
                                style: GoogleFonts.outfit(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _RequirementRow(
                                label: 'Minimum 8 characters long',
                                met: _hasMinLength,
                                accent: accent,
                              ),
                              const SizedBox(height: 8),
                              _RequirementRow(
                                label:
                                    'At least one uppercase letter and one number',
                                met: _hasUpperAndNumber,
                                accent: accent,
                              ),
                              const SizedBox(height: 8),
                              _RequirementRow(
                                label: 'At least one special character (!@#\$%)',
                                met: _hasSpecialChar,
                                accent: accent,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: CustomButton(
                    label: 'Update Password',
                    icon: Icons.verified_user_outlined,
                    isLoading: _isSubmitting,
                    onPressed: _onUpdatePassword,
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

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.label,
    required this.met,
    required this.accent,
  });

  final String label;
  final bool met;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 17,
          color: met ? accent : muted,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13,
              color: met ? AppColors.textOf(context) : muted,
            ),
          ),
        ),
      ],
    );
  }
}
