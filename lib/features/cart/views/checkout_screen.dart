// lib/features/cart/views/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../orders/cubit/order_cubit.dart';
import '../../profile/views/shipping_addresses_screen.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import 'order_success_screen.dart';

/// New Checkout screen matching `newui/checkout_noire`.
/// Uses existing OrderCubit.placeOrderFromCart and CartCubit.clearCart without modifying logic.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPayment = 'Cash on Delivery';

  void _showPaymentPicker() {
    final options = [
      ('Cash on Delivery', 'Pay when your order arrives', Icons.payments_outlined),
      ('Card Payment', 'No saved cards connected yet (UI only)', Icons.credit_card_outlined),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(ctx).padding.bottom + 20,
        ),
        decoration: BoxDecoration(
          color: AppColors.cardOf(ctx),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.borderOf(ctx))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderOf(ctx),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Payment Method',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textOf(ctx),
              ),
            ),
            const SizedBox(height: 12),
            ...options.map((opt) {
              final selected = _selectedPayment == opt.$1;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                onTap: () {
                  setState(() => _selectedPayment = opt.$1);
                  Navigator.pop(ctx);
                },
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.cardHighOf(ctx),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    opt.$3,
                    color: AppColors.accentTextOf(ctx),
                    size: 20,
                  ),
                ),
                title: Text(
                  opt.$1,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOf(ctx),
                  ),
                ),
                subtitle: Text(
                  opt.$2,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 12,
                    color: AppColors.mutedOf(ctx),
                  ),
                ),
                trailing: Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected
                      ? AppColors.accentTextOf(ctx)
                      : AppColors.mutedOf(ctx),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _placeOrder(BuildContext context, CartState state) {
    if (state.items.isEmpty) return;

    final newOrder =
        context.read<OrderCubit>().placeOrderFromCart(state.items, state.totalPrice);
    context.read<CartCubit>().clearCart();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(order: newOrder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          return Stack(
            children: [
              const NoireAmbientGlow(
                top: -80,
                right: -60,
                size: 260,
                color: AppColors.violet,
                opacity: 0.20,
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const NoireHeader(title: 'Checkout'),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                        children: [
                          // ─── Shipping Address Card ────────────────────────
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, authState) {
                              final authName = authState is AuthAuthenticated
                                  ? authState.displayName
                                  : null;
                              final name = (authName != null &&
                                      authName.trim().isNotEmpty)
                                  ? authName.trim()
                                  : 'Valued Customer';

                              return NoireCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 18,
                                          color: accent,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Shipping Address',
                                          style: GoogleFonts.outfit(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textOf(context),
                                          ),
                                        ),
                                        const Spacer(),
                                        GestureDetector(
                                          onTap: () =>
                                              Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const ShippingAddressesScreen(),
                                            ),
                                          ),
                                          child: Text(
                                            'Change',
                                            style: GoogleFonts.hankenGrotesk(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      name,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textOf(context),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Manage or select your delivery address',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12.5,
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 22),

                          // ─── Delivery ─────────────────────────────────────
                          Text(
                            'Delivery',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textOf(context),
                            ),
                          ),
                          const SizedBox(height: 10),
                          NoireCard(
                            borderColor:
                                AppColors.primary.withValues(alpha: 0.75),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardHighOf(context),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.local_shipping_outlined,
                                    color: accent,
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
                                        'Express 2-Day Delivery',
                                        style: GoogleFonts.outfit(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textOf(context),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Fast tracked shipping',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 12,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'Free',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ─── Payment ──────────────────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Payment',
                                style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textOf(context),
                                ),
                              ),
                              GestureDetector(
                                onTap: _showPaymentPicker,
                                child: Text(
                                  'Change',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          NoireCard(
                            onTap: _showPaymentPicker,
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardHighOf(context),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _selectedPayment == 'Cash on Delivery'
                                        ? Icons.payments_outlined
                                        : Icons.credit_card_outlined,
                                    color: accent,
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
                                        _selectedPayment,
                                        style: GoogleFonts.outfit(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textOf(context),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Tap to switch payment option (UI only)',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 12,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: accent,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ─── Order Summary ────────────────────────────────
                          NoireCard(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Items (${cartState.totalItemCount})',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 14,
                                        color: muted,
                                      ),
                                    ),
                                    Text(
                                      '\$${cartState.totalPrice.toStringAsFixed(2)}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Shipping',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 14,
                                        color: muted,
                                      ),
                                    ),
                                    Text(
                                      'Free',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: accent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Divider(color: AppColors.borderOf(context)),
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total',
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textOf(context),
                                      ),
                                    ),
                                    Text(
                                      '\$${cartState.totalPrice.toStringAsFixed(2)}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textOf(context),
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
                  ],
                ),
              ),

              // ─── Bottom Place Order CTA ──────────────────────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    MediaQuery.of(context).padding.bottom + 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgOf(context).withValues(alpha: 0.96),
                    border: Border(
                      top: BorderSide(color: AppColors.borderOf(context)),
                    ),
                  ),
                  child: CustomButton(
                    label:
                        'Place Order — \$${cartState.totalPrice.toStringAsFixed(2)}',
                    icon: Icons.lock_outline_rounded,
                    onPressed: cartState.items.isEmpty
                        ? null
                        : () => _placeOrder(context, cartState),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
