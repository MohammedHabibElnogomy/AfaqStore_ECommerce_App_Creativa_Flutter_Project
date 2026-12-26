// lib/features/cart/views/cart_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/cart_item_model.dart';
import '../../home/views/widgets/category_chip.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import 'checkout_screen.dart';

/// Shopping cart screen matching `newui/cart_noire`.
/// Navigates to the new `CheckoutScreen` while keeping existing CartCubit logic intact.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onContinueShopping});

  final VoidCallback? onContinueShopping;

  Future<void> _confirmClearCart(BuildContext context) async {
    final confirmed = await showNoireConfirmDialog(
      context,
      title: 'Clear Cart',
      message: 'Remove all items from your cart?',
      confirmLabel: 'Clear',
    );
    if (confirmed == true && context.mounted) {
      context.read<CartCubit>().clearCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: -100,
            left: -60,
            right: null,
            size: 260,
            color: AppColors.coral,
            opacity: 0.14,
          ),
          const NoireAmbientGlow(
            top: -80,
            right: -60,
            size: 260,
            color: AppColors.violet,
            opacity: 0.18,
          ),
          SafeArea(
            bottom: false,
            child: BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                return Column(
                  children: [
                    // ─── Header ──────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Row(
                        children: [
                          Text(
                            'Cart',
                            style: GoogleFonts.outfit(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: AppColors.textOf(context),
                            ),
                          ),
                          const Spacer(),
                          if (state.totalItemCount > 0) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardOf(context),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              child: Text(
                                '${state.totalItemCount} item${state.totalItemCount == 1 ? '' : 's'}',
                                style: GoogleFonts.hankenGrotesk(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedOf(context),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            NoireCircleIconButton(
                              icon: Icons.delete_sweep_outlined,
                              size: 36,
                              iconSize: 18,
                              iconColor: AppColors.dangerTextOf(context),
                              onTap: () => _confirmClearCart(context),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // ─── Empty State ─────────────────────────────────────────
                    if (state.items.isEmpty)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 84),
                          child: EmptyStateWidget(
                            icon: Icons.shopping_bag_outlined,
                            title: 'Your cart is empty',
                            subtitle:
                                'Add items from the catalog to get started.',
                            action: onContinueShopping == null
                                ? null
                                : SizedBox(
                                    width: 210,
                                    child: CustomButton(
                                      label: 'Start Shopping',
                                      trailingIcon: Icons.arrow_forward_rounded,
                                      onPressed: onContinueShopping,
                                      height: 48,
                                    ),
                                  ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            6,
                            16,
                            MediaQuery.of(context).padding.bottom + 112,
                          ),
                          children: [
                            // Cart Items
                            ...state.items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _CartItemCard(item: item),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Summary Card
                            _CartSummaryCard(
                              state: state,
                              onCheckout: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CheckoutScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item});

  final CartItemModel item;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final subtitle = item.product.brand.isNotEmpty
        ? '${item.product.brand} · ${formatCategoryLabel(item.product.category)}'
        : formatCategoryLabel(item.product.category);

    return NoireCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: 78,
              height: 78,
              color: isDark
                  ? const Color(0xFFEBE6DF)
                  : AppColors.lightSurfaceVariant,
              child: CachedNetworkImage(
                imageUrl: item.product.thumbnail,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Icon(
                  Icons.image_outlined,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOf(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 12,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Pill Quantity Stepper
                    Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.cardHighOf(context),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.borderOf(context),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperButton(
                            icon: Icons.remove_rounded,
                            onTap: () => context
                                .read<CartCubit>()
                                .decrementQuantity(item.product.id),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              item.quantity.toString().padLeft(2, '0'),
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textOf(context),
                              ),
                            ),
                          ),
                          _StepperButton(
                            icon: Icons.add_rounded,
                            onTap: () => context
                                .read<CartCubit>()
                                .incrementQuantity(item.product.id),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '\$${item.totalPrice.toStringAsFixed(2)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: 26,
        height: 26,
        child: Icon(icon, size: 15, color: AppColors.mutedOf(context)),
      ),
    );
  }
}

class _CartSummaryCard extends StatelessWidget {
  const _CartSummaryCard({
    required this.state,
    required this.onCheckout,
  });

  final CartState state;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    final accent = AppColors.accentTextOf(context);
    final progress = (state.totalPrice / 50.0).clamp(0.0, 1.0);
    final unlocked = state.totalPrice >= 50.0;
    final filledSegments = (progress * 4).ceil().clamp(1, 4);

    return NoireCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 20,
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: GoogleFonts.hankenGrotesk(
                fontSize: 13,
                color: muted,
              ),
              children: unlocked
                  ? [
                      const TextSpan(text: 'You unlocked '),
                      TextSpan(
                        text: 'free express delivery',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ]
                  : [
                      const TextSpan(text: 'Add '),
                      TextSpan(
                        text:
                            '\$${(50.0 - state.totalPrice).toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                      const TextSpan(text: ' more for express delivery'),
                    ],
            ),
          ),
          const SizedBox(height: 12),

          // 4-Segment Coral→Violet Progress Bar
          Row(
            children: List.generate(4, (i) {
              final active = unlocked || i < filledSegments;
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    gradient: active ? AppColors.brandGradient : null,
                    color: active ? null : AppColors.borderOf(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 18),

          _SummaryRow(
            label: 'Subtotal',
            value: '\$${state.totalPrice.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Shipping',
            value: 'Free',
            valueColor: accent,
          ),
          const SizedBox(height: 14),
          Divider(color: AppColors.borderOf(context)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                '\$${state.totalPrice.toStringAsFixed(2)}',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOf(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          CustomButton(
            label: 'Checkout',
            onPressed: onCheckout,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.hankenGrotesk(
            fontSize: 14,
            color: AppColors.mutedOf(context),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textOf(context),
          ),
        ),
      ],
    );
  }
}
