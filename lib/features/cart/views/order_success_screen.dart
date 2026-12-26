// lib/features/cart/views/order_success_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/order_model.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../profile/views/order_history_screen.dart';

/// New Order Success screen matching `newui/order_success_noire`.
/// Displays real fields from the newly created OrderModel.
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final authName =
        authState is AuthAuthenticated ? authState.displayName : null;
    final authEmail = authState is AuthAuthenticated ? authState.email : '';
    final recipient = (authName != null && authName.trim().isNotEmpty)
        ? authName.trim()
        : (authEmail.contains('@')
            ? authEmail.split('@').first
            : 'Valued Customer');

    final accent = AppColors.accentTextOf(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: const Alignment(0, -0.55),
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.violet.withValues(alpha: isDark ? 0.25 : 0.12),
                        AppColors.coral.withValues(alpha: isDark ? 0.12 : 0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                children: [
                  const Spacer(),

                  // Layered Checkmark Badge + Confetti Dots
                  SizedBox(
                    width: 210,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 8,
                          left: 28,
                          child: _Dot(size: 10, color: AppColors.coralLight),
                        ),
                        Positioned(
                          top: 14,
                          right: 34,
                          child: _Dot(size: 9, color: AppColors.star),
                        ),
                        Positioned(
                          bottom: 18,
                          left: 18,
                          child: _Dot(
                            size: 8,
                            color: AppColors.violetLight,
                            outlined: true,
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          right: 26,
                          child: _Dot(size: 11, color: AppColors.primary),
                        ),
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: AppColors.cardOf(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.borderOf(context),
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 78,
                              height: 78,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradientDiagonal,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.violet
                                        .withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 38,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Your order is placed\nsuccessfully',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      height: 1.2,
                      color: AppColors.textOf(context),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Order Summary Card (real OrderModel data)
                  NoireCard(
                    padding: const EdgeInsets.all(18),
                    borderRadius: 20,
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.inventory_2_outlined,
                          label: 'Order ID',
                          value: order.id,
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Recipient',
                          value: recipient,
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Order Date',
                          value: order.date,
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          icon: Icons.shopping_bag_outlined,
                          label: 'Items (${order.itemCount})',
                          value: '\$${order.total.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          icon: Icons.local_shipping_outlined,
                          label: 'Status',
                          value: order.status,
                        ),
                        const SizedBox(height: 16),
                        Divider(color: AppColors.borderOf(context)),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const OrderHistoryScreen(),
                            ),
                          ),
                          child: Text(
                            'Track Order',
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: accent,
                              decoration: TextDecoration.underline,
                              decorationColor: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  CustomButton(
                    label: 'Back to Home',
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.mutedOf(context)),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.hankenGrotesk(
            fontSize: 13.5,
            color: AppColors.mutedOf(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textOf(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
    required this.color,
    this.outlined = false,
  });

  final double size;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: outlined ? Colors.transparent : color,
        border: outlined ? Border.all(color: color, width: 1.5) : null,
      ),
    );
  }
}
