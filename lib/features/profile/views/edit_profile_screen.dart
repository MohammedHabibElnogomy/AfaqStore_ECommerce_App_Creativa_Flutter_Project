// lib/features/profile/views/edit_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import 'change_password_screen.dart';

/// Edit Profile screen matching `newui/edit_profile_noire`.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();

  String _selectedGender = 'Male';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadInitialValues();
  }

  Future<void> _loadInitialValues() async {
    final authState = context.read<AuthCubit>().state;
    final authName =
        authState is AuthAuthenticated ? (authState.displayName ?? '') : '';
    final authEmail = authState is AuthAuthenticated ? authState.email : '';

    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    final savedName = prefs.getString('profile_full_name');
    final savedUsername = prefs.getString('profile_username');
    final savedPhone = prefs.getString('profile_phone');
    final savedBirthDate = prefs.getString('profile_birth_date');
    final savedGender = prefs.getString('profile_gender');

    final resolvedName = (savedName != null && savedName.isNotEmpty)
        ? savedName
        : (authName.isNotEmpty ? authName : 'Alex Rivera');
    final defaultHandle =
        '@${resolvedName.toLowerCase().replaceAll(RegExp(r'\s+'), '.')}';

    setState(() {
      _nameController.text = resolvedName;
      _usernameController.text =
          (savedUsername != null && savedUsername.isNotEmpty)
              ? savedUsername
              : defaultHandle;
      _emailController.text =
          authEmail.isNotEmpty ? authEmail : 'customer@afaqstore.co';
      _phoneController.text =
          (savedPhone != null && savedPhone.isNotEmpty)
              ? savedPhone
              : '+1 (512) 490-8843';
      _birthDateController.text =
          (savedBirthDate != null && savedBirthDate.isNotEmpty)
              ? savedBirthDate
              : '05/14/1996';
      if (savedGender != null &&
          const ['Male', 'Female', 'Other'].contains(savedGender)) {
        _selectedGender = savedGender;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1996, 5, 14),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      final yyyy = picked.year.toString();
      setState(() => _birthDateController.text = '$mm/$dd/$yyyy');
    }
  }

  Future<void> _onSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_full_name', _nameController.text.trim());
    await prefs.setString('profile_username', _usernameController.text.trim());
    await prefs.setString('profile_phone', _phoneController.text.trim());
    await prefs.setString(
        'profile_birth_date', _birthDateController.text.trim());
    await prefs.setString('profile_gender', _selectedGender);

    if (!mounted) return;
    setState(() => _isSaving = false);
    showNoireSnackBar(context, 'Profile changes saved.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);
    final textPrimary = AppColors.textOf(context);

    final initial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()[0].toUpperCase()
        : 'A';

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: -80,
            left: null,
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
                const NoireHeader(title: 'Edit Profile'),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        // Avatar block
                        Center(
                          child: Column(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 86,
                                    height: 86,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradientDiagonal,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.violet
                                              .withValues(alpha: 0.28),
                                          blurRadius: 20,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        initial,
                                        style: GoogleFonts.outfit(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: GestureDetector(
                                      onTap: () => showNoireSnackBar(
                                        context,
                                        'Photo upload is UI-only in this build.',
                                        icon: Icons.camera_alt_outlined,
                                      ),
                                      child: Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: AppColors.cardHighOf(context),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.borderOf(context),
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.camera_alt_outlined,
                                          size: 15,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => showNoireSnackBar(
                                  context,
                                  'Photo upload is UI-only in this build.',
                                  icon: Icons.camera_alt_outlined,
                                ),
                                child: Text(
                                  'Change profile photo',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Personal Information Card
                        NoireCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Personal Information',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _LabeledField(
                                label: 'Full Name',
                                controller: _nameController,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                              _LabeledField(
                                label: 'Username',
                                controller: _usernameController,
                              ),
                              const SizedBox(height: 12),
                              _LabeledField(
                                label: 'Email Address',
                                controller: _emailController,
                                readOnly: true,
                              ),
                              const SizedBox(height: 12),
                              _LabeledField(
                                label: 'Phone Number',
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _LabeledField(
                                      label: 'Birth Date',
                                      controller: _birthDateController,
                                      readOnly: true,
                                      onTap: _pickBirthDate,
                                      suffixIcon: Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Gender',
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: muted,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        DropdownButtonFormField<String>(
                                          initialValue: _selectedGender,
                                          dropdownColor:
                                              AppColors.cardOf(context),
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 14,
                                            color: textPrimary,
                                          ),
                                          decoration: InputDecoration(
                                            filled: true,
                                            fillColor:
                                                AppColors.surfaceLowOf(context),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 13,
                                            ),
                                          ),
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'Male',
                                              child: Text('Male'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Female',
                                              child: Text('Female'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Other',
                                              child: Text('Other'),
                                            ),
                                          ],
                                          onChanged: (v) {
                                            if (v != null) {
                                              setState(
                                                () => _selectedGender = v,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Security Shortcuts Card
                        NoireCard(
                          padding: EdgeInsets.zero,
                          borderRadius: 18,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.lock_outline_rounded,
                                        color: accent, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Password',
                                            style: GoogleFonts.hankenGrotesk(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: textPrimary,
                                            ),
                                          ),
                                          Text(
                                            'Manage your account password',
                                            style: GoogleFonts.hankenGrotesk(
                                              fontSize: 12,
                                              color: muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const ChangePasswordScreen(),
                                        ),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              AppColors.cardHighOf(context),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: AppColors.borderOf(context),
                                          ),
                                        ),
                                        child: Text(
                                          'Change',
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(
                                height: 1,
                                color: AppColors.borderOf(context),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.verified_user_outlined,
                                        color: accent, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Email Verification',
                                            style: GoogleFonts.hankenGrotesk(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: textPrimary,
                                            ),
                                          ),
                                          Text(
                                            'OTP verified via Afaq Auth',
                                            style: GoogleFonts.hankenGrotesk(
                                              fontSize: 12,
                                              color: muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.16),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: accent.withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Text(
                                        'Active',
                                        style: GoogleFonts.hankenGrotesk(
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
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Save Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: CustomButton(
                    label: 'Save Changes',
                    icon: Icons.check_rounded,
                    isLoading: _isSaving,
                    onPressed: _onSave,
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

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    this.readOnly = false,
    this.keyboardType,
    this.onTap,
    this.suffixIcon,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final TextInputType? keyboardType;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.hankenGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          onTap: onTap,
          validator: validator,
          style: GoogleFonts.hankenGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: readOnly ? muted : AppColors.textOf(context),
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceLowOf(context),
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
          ),
        ),
      ],
    );
  }
}
