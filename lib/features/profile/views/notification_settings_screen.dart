// lib/features/profile/views/notification_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/noire_widgets.dart';

/// Notifications preferences screen matching `newui/notification_settings_noire`.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _orderStatus = true;
  bool _paymentReceipts = true;
  bool _flashDeals = true;
  bool _wishlistDrops = false;
  bool _pushNotifications = true;
  bool _emailDigest = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _orderStatus = prefs.getBool('notif_order_status') ?? true;
      _paymentReceipts = prefs.getBool('notif_payment_receipts') ?? true;
      _flashDeals = prefs.getBool('notif_flash_deals') ?? true;
      _wishlistDrops = prefs.getBool('notif_wishlist_drops') ?? false;
      _pushNotifications = prefs.getBool('notif_push') ?? true;
      _emailDigest = prefs.getBool('notif_email_digest') ?? false;
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_order_status', _orderStatus);
    await prefs.setBool('notif_payment_receipts', _paymentReceipts);
    await prefs.setBool('notif_flash_deals', _flashDeals);
    await prefs.setBool('notif_wishlist_drops', _wishlistDrops);
    await prefs.setBool('notif_push', _pushNotifications);
    await prefs.setBool('notif_email_digest', _emailDigest);
    if (!mounted) return;
    showNoireSnackBar(context, 'Notification preferences saved.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);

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
                const NoireHeader(title: 'Notifications'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _SectionHeader('Orders & Delivery', muted),
                      const SizedBox(height: 10),
                      NoireCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: [
                            _NotifSwitchTile(
                              icon: Icons.local_shipping_outlined,
                              iconColor: accent,
                              title: 'Order Status Updates',
                              subtitle: 'Shipping, out for delivery & arrival',
                              value: _orderStatus,
                              onChanged: (v) =>
                                  setState(() => _orderStatus = v),
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(context),
                            ),
                            _NotifSwitchTile(
                              icon: Icons.receipt_long_outlined,
                              iconColor: accent,
                              title: 'Payment & Receipts',
                              subtitle: 'Instant invoices and refund alerts',
                              value: _paymentReceipts,
                              onChanged: (v) =>
                                  setState(() => _paymentReceipts = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      _SectionHeader('Offers & Wishlist', muted),
                      const SizedBox(height: 10),
                      NoireCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: [
                            _NotifSwitchTile(
                              icon: Icons.local_offer_outlined,
                              iconColor: AppColors.coralLight,
                              title: 'Flash Deals & Drops',
                              subtitle: 'Early access to seasonal sales',
                              value: _flashDeals,
                              onChanged: (v) => setState(() => _flashDeals = v),
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(context),
                            ),
                            _NotifSwitchTile(
                              icon: Icons.favorite_border_rounded,
                              iconColor: accent,
                              title: 'Wishlist Price Drops',
                              subtitle: 'Alerts when saved items go on sale',
                              value: _wishlistDrops,
                              onChanged: (v) =>
                                  setState(() => _wishlistDrops = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      _SectionHeader('Channels', muted),
                      const SizedBox(height: 10),
                      NoireCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: [
                            _NotifSwitchTile(
                              icon: Icons.notifications_active_outlined,
                              iconColor: accent,
                              title: 'Push Notifications',
                              value: _pushNotifications,
                              onChanged: (v) =>
                                  setState(() => _pushNotifications = v),
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(context),
                            ),
                            _NotifSwitchTile(
                              icon: Icons.mail_outline_rounded,
                              iconColor: accent,
                              title: 'Email Digest',
                              value: _emailDigest,
                              onChanged: (v) =>
                                  setState(() => _emailDigest = v),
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
                    label: 'Save Preferences',
                    icon: Icons.check_rounded,
                    onPressed: _savePrefs,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, this.color);

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.hankenGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}

class _NotifSwitchTile extends StatelessWidget {
  const _NotifSwitchTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceLowOf(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOf(context),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 12,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
