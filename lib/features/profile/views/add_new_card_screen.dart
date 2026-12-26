// lib/features/profile/views/add_new_card_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';

/// Saved payment card model returned from [AddNewCardScreen].
class SavedCardModel {
  const SavedCardModel({
    required this.brand,
    required this.last4,
    required this.cardholder,
    required this.expiry,
    required this.isDefault,
  });

  final String brand;
  final String last4;
  final String cardholder;
  final String expiry;
  final bool isDefault;

  SavedCardModel copyWith({bool? isDefault}) {
    return SavedCardModel(
      brand: brand,
      last4: last4,
      cardholder: cardholder,
      expiry: expiry,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

/// Add New Card screen matching `newui/add_new_card_noire`.
class AddNewCardScreen extends StatefulWidget {
  const AddNewCardScreen({super.key});

  @override
  State<AddNewCardScreen> createState() => _AddNewCardScreenState();
}

class _AddNewCardScreenState extends State<AddNewCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Alex Rivera');
  final _numberController = TextEditingController(text: '4532 7104 3829 8912');
  final _expiryController = TextEditingController(text: '09/29');
  final _cvvController = TextEditingController();

  bool _setAsDefault = true;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_refresh);
    _numberController.addListener(_refresh);
    _expiryController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String get _digitsOnly =>
      _numberController.text.replaceAll(RegExp(r'\D'), '');

  String get _previewNumber {
    final digits = _digitsOnly;
    if (digits.length >= 8) {
      final first4 = digits.substring(0, 4);
      final last4 = digits.substring(digits.length - 4);
      return '$first4  ••••  ••••  $last4';
    }
    return '••••  ••••  ••••  ••••';
  }

  String get _detectedBrand {
    final d = _digitsOnly;
    if (d.startsWith('4')) return 'VISA';
    if (d.startsWith('5')) return 'MASTERCARD';
    return 'CARD';
  }

  void _onSaveCard() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final digits = _digitsOnly;
    final last4 = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : digits.padLeft(4, '0');

    Navigator.of(context).pop(
      SavedCardModel(
        brand: _detectedBrand == 'MASTERCARD' ? 'Mastercard' : _detectedBrand,
        last4: last4,
        cardholder: _nameController.text.trim(),
        expiry: _expiryController.text.trim(),
        isDefault: _setAsDefault,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                const NoireHeader(title: 'Add New Card'),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        // Live Gradient Card Preview
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradientDiagonal,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.violet.withValues(alpha: 0.28),
                                blurRadius: 22,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _detectedBrand,
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.contactless_outlined,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              Text(
                                _previewNumber,
                                style: GoogleFonts.outfit(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                  color: Colors.white,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Cardholder',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 11,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      Text(
                                        _nameController.text.trim().isEmpty
                                            ? 'Your Name'
                                            : _nameController.text.trim(),
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Expires',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 11,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      Text(
                                        _expiryController.text.trim().isEmpty
                                            ? 'MM/YY'
                                            : _expiryController.text.trim(),
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Card Details Form
                        NoireCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Card Details',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _CardFieldLabel('Cardholder Name', muted),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _nameController,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.surfaceLowOf(context),
                                  hintText: 'Alex Rivera',
                                ),
                              ),
                              const SizedBox(height: 12),
                              _CardFieldLabel('Card Number', muted),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _numberController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(16),
                                  _CardNumberFormatter(),
                                ],
                                validator: (v) => _digitsOnly.length < 12
                                    ? 'Enter valid card number'
                                    : null,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.surfaceLowOf(context),
                                  hintText: '0000 0000 0000 0000',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _CardFieldLabel('Expiry Date', muted),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _expiryController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(5),
                                          ],
                                          validator: (v) =>
                                              (v == null || v.trim().length < 4)
                                                  ? 'MM/YY'
                                                  : null,
                                          decoration: InputDecoration(
                                            filled: true,
                                            fillColor:
                                                AppColors.surfaceLowOf(context),
                                            hintText: 'MM/YY',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _CardFieldLabel('CVV', muted),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _cvvController,
                                          obscureText: true,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(4),
                                          ],
                                          validator: (v) =>
                                              (v == null || v.length < 3)
                                                  ? 'CVV'
                                                  : null,
                                          decoration: InputDecoration(
                                            filled: true,
                                            fillColor:
                                                AppColors.surfaceLowOf(context),
                                            hintText: '•••',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: _setAsDefault,
                                      activeColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: (v) => setState(
                                        () => _setAsDefault = v ?? true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Set as default payment method',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 13,
                                      color: textPrimary,
                                    ),
                                  ),
                                ],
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
                    label: 'Save Card',
                    icon: Icons.add_card_rounded,
                    onPressed: _onSaveCard,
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

class _CardFieldLabel extends StatelessWidget {
  const _CardFieldLabel(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.hankenGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
