// lib/features/profile/views/order_history_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/order_model.dart';
import '../../orders/cubit/order_cubit.dart';

/// Order history screen matching `newui/order_history_noire`.
/// Displays real orders from OrderCubit with client-side status filter pills.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _filter = 'All';

  void _showReceiptSheet(OrderModel order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(ctx).padding.bottom + 24,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.id,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOf(ctx),
                  ),
                ),
                _StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Ordered on ${order.date} · ${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
              style: GoogleFonts.hankenGrotesk(
                fontSize: 12.5,
                color: AppColors.mutedOf(ctx),
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: AppColors.borderOf(ctx)),
            const SizedBox(height: 12),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: AppColors.accentTextOf(ctx),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13.5,
                          color: AppColors.textOf(ctx),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Divider(color: AppColors.borderOf(ctx)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Paid',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedOf(ctx),
                  ),
                ),
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOf(ctx),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: Stack(
        children: [
          const NoireAmbientGlow(
            top: -90,
            right: -70,
            size: 240,
            color: AppColors.violet,
            opacity: 0.18,
          ),
          SafeArea(
            child: BlocBuilder<OrderCubit, OrderState>(
              builder: (context, state) {
                final allOrders = state.orders;
                final filtered = _filter == 'All'
                    ? allOrders
                    : allOrders
                        .where((o) =>
                            o.status.toLowerCase() == _filter.toLowerCase())
                        .toList();

                final tabs = [
                  'All',
                  'Placed',
                  'In Transit',
                  'Delivered',
                ];

                return Column(
                  children: [
                    const NoireHeader(title: 'Order History'),

                    if (allOrders.isNotEmpty) ...[
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: tabs.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final t = tabs[index];
                            final label = t == 'All'
                                ? 'All (${allOrders.length})'
                                : t;
                            return NoireFilterPill(
                              label: label,
                              isSelected: _filter == t,
                              onTap: () => setState(() => _filter = t),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    Expanded(
                      child: filtered.isEmpty
                          ? EmptyStateWidget(
                              icon: Icons.receipt_long_rounded,
                              title: allOrders.isEmpty
                                  ? 'No Orders Yet'
                                  : 'No $_filter Orders',
                              subtitle: allOrders.isEmpty
                                  ? 'When you place orders, they will appear here.'
                                  : 'Try selecting a different status filter.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final order = filtered[index];
                                return _OrderCard(
                                  order: order,
                                  onViewReceipt: () => _showReceiptSheet(order),
                                );
                              },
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

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onViewReceipt,
  });

  final OrderModel order;
  final VoidCallback onViewReceipt;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);
    final accent = AppColors.accentTextOf(context);
    final isDelivered = order.status.toLowerCase() == 'delivered';

    return NoireCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.date} · ${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 12,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 12),
          ...order.items.take(3).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDelivered ? muted : accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          item,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 13.5,
                            color: AppColors.textOf(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (order.items.length > 3)
            Text(
              '+${order.items.length - 3} more item${order.items.length - 3 == 1 ? '' : 's'}',
              style: GoogleFonts.hankenGrotesk(
                fontSize: 12,
                color: muted,
              ),
            ),
          const SizedBox(height: 12),
          Divider(color: AppColors.borderOf(context)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${order.total.toStringAsFixed(2)}',
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOf(context),
                ),
              ),
              GestureDetector(
                onTap: onViewReceipt,
                child: Text(
                  'View Receipt',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final lower = status.toLowerCase();
    final isActive = lower == 'in transit' || lower == 'shipped' || lower == 'placed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
      decoration: BoxDecoration(
        gradient: isActive ? AppColors.brandGradient : null,
        color: isActive ? null : AppColors.cardHighOf(context),
        borderRadius: BorderRadius.circular(999),
        border: isActive ? null : Border.all(color: AppColors.borderOf(context)),
      ),
      child: Text(
        status,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white : AppColors.mutedOf(context),
        ),
      ),
    );
  }
}
