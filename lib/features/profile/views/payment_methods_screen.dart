// lib/features/profile/views/payment_methods_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import 'add_new_card_screen.dart';

/// Payment Methods screen matching `newui/payment_methods_noire`.
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  late List<SavedCardModel> _cards;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    final holder = authState is AuthAuthenticated &&
            (authState.displayName?.trim().isNotEmpty ?? false)
        ? authState.displayName!.trim()
        : 'Alex Rivera';

    _cards = [
      SavedCardModel(
        brand: 'VISA',
        last4: '4821',
        cardholder: holder,
        expiry: '08/28',
        isDefault: true,
      ),
      SavedCardModel(
        brand: 'Mastercard',
        last4: '9104',
        cardholder: holder,
        expiry: '11/27',
        isDefault: false,
      ),
    ];
  }

  void _setDefault(int index) {
    setState(() {
      _cards = [
        for (int i = 0; i < _cards.length; i++)
          _cards[i].copyWith(isDefault: i == index),
      ];
    });
    showNoireSnackBar(
      context,
      '${_cards[index].brand} •••• ${_cards[index].last4} set as default.',
    );
  }

  Future<void> _onAddNewCard() async {
    final newCard = await Navigator.of(context).push<SavedCardModel>(
      MaterialPageRoute(builder: (_) => const AddNewCardScreen()),
    );
    if (newCard != null && mounted) {
      setState(() {
        if (newCard.isDefault) {
          _cards = [
            newCard,
            ..._cards.map((c) => c.copyWith(isDefault: false)),
          ];
        } else {
          _cards.add(newCard);
        }
      });
      showNoireSnackBar(context, 'Card ending in ${newCard.last4} added.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);
    final textPrimary = AppColors.textOf(context);

    final defaultIndex = _cards.indexWhere((c) => c.isDefault);
    final primaryCard =
        defaultIndex >= 0 ? _cards[defaultIndex] : _cards.first;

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
                const NoireHeader(title: 'Payment Methods'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Text(
                        'Saved Cards',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Primary Gradient Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradientDiagonal,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.violet.withValues(alpha: 0.26),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  primaryCard.brand.toUpperCase(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Default',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              '••••  ••••  ••••  ${primaryCard.last4}',
                              style: GoogleFonts.outfit(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                                color: Colors.white,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Cardholder',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 11,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    Text(
                                      primaryCard.cardholder,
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
                                      primaryCard.expiry,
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
                      const SizedBox(height: 12),

                      // Other Saved Cards
                      for (int i = 0; i < _cards.length; i++)
                        if (_cards[i] != primaryCard) ...[
                          NoireCard(
                            padding: const EdgeInsets.all(14),
                            borderRadius: 18,
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLowOf(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.borderOf(context),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.credit_card_rounded,
                                    color: AppColors.coralLight,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_cards[i].brand} •••• ${_cards[i].last4}',
                                        style: GoogleFonts.outfit(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Expires ${_cards[i].expiry}',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 12,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _setDefault(i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardHighOf(context),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.borderOf(context),
                                      ),
                                    ),
                                    child: Text(
                                      'Set Default',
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
                          const SizedBox(height: 12),
                        ],

                      const SizedBox(height: 10),
                      Text(
                        'Digital Wallets',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      NoireCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: [
                            _WalletRow(
                              icon: Icons.account_balance_wallet_outlined,
                              title: 'Afaq Pay Wallet',
                              subtitle: 'Balance: \$125.00',
                              badge: 'Active',
                              isPillBadge: true,
                              accent: accent,
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(context),
                            ),
                            _WalletRow(
                              icon: Icons.contactless_outlined,
                              title: 'Apple Pay',
                              subtitle: 'Express checkout',
                              badge: 'Connected',
                              isPillBadge: false,
                              accent: accent,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: CustomButton(
                    label: 'Add New Card',
                    icon: Icons.add_rounded,
                    onPressed: _onAddNewCard,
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

class _WalletRow extends StatelessWidget {
  const _WalletRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.isPillBadge,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final bool isPillBadge;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surfaceLowOf(context),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOf(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 12,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          if (isPillBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            )
          else
            Text(
              badge,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
        ],
      ),
    );
  }
}
