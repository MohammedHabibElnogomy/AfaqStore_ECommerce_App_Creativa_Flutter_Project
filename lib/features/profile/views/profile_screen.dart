// lib/features/profile/views/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../auth/views/login_screen.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../cart/cubit/cart_state.dart';
import '../../orders/cubit/order_cubit.dart';
import '../../product/views/manage_products_screen.dart';
import '../../wishlist/cubit/wishlist_cubit.dart';
import '../cubit/theme_cubit.dart';
import '../cubit/theme_state.dart';
import 'about_us_screen.dart';
import 'change_password_screen.dart';
import 'contact_us_screen.dart';
import 'edit_profile_screen.dart';
import 'notification_settings_screen.dart';
import 'order_history_screen.dart';
import 'payment_methods_screen.dart';
import 'privacy_policy_screen.dart';
import 'shipping_addresses_screen.dart';

/// Profile screen matching `newui/profile_noire`.
/// Preserves AuthCubit, ThemeCubit (Dark Mode toggle), and all existing navigation items.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showNoireConfirmDialog(
      context,
      title: 'Sign Out',
      message: AppStrings.logoutConfirm,
      confirmLabel: 'Sign Out',
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthCubit>().signOut();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final danger = AppColors.dangerTextOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: -100,
            left: -70,
            right: null,
            size: 260,
            color: AppColors.coral,
            opacity: 0.16,
          ),
          const NoireAmbientGlow(
            top: -80,
            right: -70,
            size: 260,
            color: AppColors.violet,
            opacity: 0.22,
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                20,
                16,
                MediaQuery.of(context).padding.bottom + 112,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── User Identity Block ──────────────────────────────────
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, authState) {
                      final authName = authState is AuthAuthenticated
                          ? authState.displayName
                          : null;
                      final rawName =
                          (authName != null && authName.trim().isNotEmpty)
                              ? authName.trim()
                              : null;
                      final email = (authState is AuthAuthenticated &&
                              authState.email.isNotEmpty)
                          ? authState.email
                          : 'customer@afaqstore.co';
                      final emailPrefix =
                          email.contains('@') ? email.split('@').first : '';
                      final displayName = rawName ??
                          (emailPrefix.isNotEmpty
                              ? emailPrefix
                              : 'Valued Customer');

                      return Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              gradient: AppColors.brandGradientDiagonal,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.violet
                                      .withValues(alpha: 0.28),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                displayName.isNotEmpty
                                    ? displayName[0].toUpperCase()
                                    : 'U',
                                style: GoogleFonts.outfit(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    color: AppColors.mutedOf(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // ─── Live 3-Column Stats Row ──────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: BlocBuilder<OrderCubit, OrderState>(
                          builder: (context, orderState) {
                            return _StatCard(
                              value: '${orderState.orders.length}',
                              label: 'Orders',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BlocBuilder<WishlistCubit, WishlistState>(
                          builder: (context, wishlistState) {
                            return _StatCard(
                              value: '${wishlistState.items.length}',
                              label: 'Wishlist',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BlocBuilder<CartCubit, CartState>(
                          builder: (context, cartState) {
                            return _StatCard(
                              value: '${cartState.totalItemCount}',
                              label: 'In Cart',
                              valueColor: accent,
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // ─── Grouped Menu Container ───────────────────────────────
                  NoireCard(
                    padding: EdgeInsets.zero,
                    borderRadius: 20,
                    child: Column(
                      children: [
                        _MenuRow(
                          icon: Icons.person_outline_rounded,
                          title: 'Edit Profile',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EditProfileScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.lock_outline_rounded,
                          title: 'Change Password',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ChangePasswordScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.inventory_2_outlined,
                          title: 'Product Management',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ManageProductsScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.receipt_long_outlined,
                          title: 'My Orders',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const OrderHistoryScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.location_on_outlined,
                          title: 'Shipping Addresses',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ShippingAddressesScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.credit_card_outlined,
                          title: 'Payment Methods',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PaymentMethodsScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.notifications_none_rounded,
                          title: 'Notifications',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NotificationSettingsScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        // Preserved Dark Mode toggle feature
                        BlocBuilder<ThemeCubit, ThemeState>(
                          builder: (context, themeState) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    themeState.isDarkMode
                                        ? Icons.dark_mode_outlined
                                        : Icons.light_mode_outlined,
                                    size: 21,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      AppStrings.darkMode,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textOf(context),
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: themeState.isDarkMode,
                                    onChanged: (_) => context
                                        .read<ThemeCubit>()
                                        .toggleTheme(),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.shield_outlined,
                          title: 'Privacy Policy',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PrivacyPolicyScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.info_outline_rounded,
                          title: 'About Us',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AboutUsScreen(),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          icon: Icons.help_outline_rounded,
                          title: 'Contact Us',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ContactUsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ─── Sign Out Pill Button ─────────────────────────────────
                  Material(
                    color: AppColors.cardOf(context),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _confirmSignOut(context),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.borderOf(context),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.logout,
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: danger,
                            ),
                          ),
                        ),
                      ),
                    ),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    this.valueColor,
  });

  final String value;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return NoireCard(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      borderRadius: 16,
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textOf(context),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 12,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 21, color: AppColors.accentTextOf(context)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textOf(context),
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.mutedOf(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.borderOf(context),
    );
  }
}
