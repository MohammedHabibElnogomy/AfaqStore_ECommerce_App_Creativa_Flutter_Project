// lib/features/profile/views/contact_us_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/noire_widgets.dart';

/// Contact Us screen matching `newui/contact_us_noire`.
/// Preserves all existing fields and validation rules.
class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedTopic = 'Order Status & Tracking';
  bool _isSending = false;

  static const List<String> _topics = [
    'Order Status & Tracking',
    'Returns & Refunds',
    'Product Inquiry',
    'Account & Technical Support',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isSending = true);

      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        setState(() => _isSending = false);
        _nameController.clear();
        _emailController.clear();
        _messageController.clear();

        showNoireSnackBar(
          context,
          'Thank you! Your message has been sent successfully.',
          duration: const Duration(seconds: 3),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);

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
                const NoireHeader(title: 'Contact Us'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      MediaQuery.of(context).viewInsets.bottom + 28,
                    ),
                    child: Column(
                      children: [
                        // Quick Contact Info Row
                        Row(
                          children: [
                            Expanded(
                              child: _QuickContactCard(
                                icon: Icons.mail_outline_rounded,
                                title: 'Email',
                                value: 'support@afaqstore.co',
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: _QuickContactCard(
                                icon: Icons.call_outlined,
                                title: 'Phone',
                                value: '(512) 490-8800',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Form Card
                        NoireCard(
                          padding: const EdgeInsets.all(18),
                          borderRadius: 20,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Send a Message',
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Topic Dropdown (UI-only)
                                Text(
                                  'Topic',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedTopic,
                                  dropdownColor: AppColors.cardHighOf(context),
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: muted,
                                  ),
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textOf(context),
                                  ),
                                  items: _topics
                                      .map(
                                        (topic) => DropdownMenuItem(
                                          value: topic,
                                          child: Text(
                                            topic,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _selectedTopic = v);
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),

                                // Existing Name Field + Validation
                                CustomTextField(
                                  controller: _nameController,
                                  label: 'Your Name',
                                  hint: 'Enter your name',
                                  prefixIcon: Icons.person_outline_rounded,
                                  textInputAction: TextInputAction.next,
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Please enter your name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),

                                // Existing Email Field + Validation
                                CustomTextField(
                                  controller: _emailController,
                                  label: 'Email Address',
                                  hint: 'you@example.com',
                                  prefixIcon: Icons.mail_outline_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!val.contains('@')) {
                                      return 'Enter a valid email address';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),

                                // Existing Message Field + Validation
                                CustomTextField(
                                  controller: _messageController,
                                  label: 'Message',
                                  hint: 'How can we help?',
                                  maxLines: 4,
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Please enter a message';
                                    }
                                    if (val.trim().length < 10) {
                                      return 'Message must be at least 10 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                CustomButton(
                                  label: 'Send Message',
                                  icon: Icons.send_rounded,
                                  isLoading: _isSending,
                                  onPressed: _submitForm,
                                ),
                              ],
                            ),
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

class _QuickContactCard extends StatelessWidget {
  const _QuickContactCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return NoireCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.accentTextOf(context)),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textOf(context),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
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
