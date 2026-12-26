// lib/features/wishlist/views/wishlist_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/product_model.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../product/views/product_detail_screen.dart';
import '../cubit/wishlist_cubit.dart';

/// Wishlist screen matching `newui/wishlist_noire`.
/// Preserves WishlistCubit features and wires Move to Cart / Add all to cart to CartCubit.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({
    super.key,
    this.onExplorePressed,
  });

  final VoidCallback? onExplorePressed;

  Future<void> _confirmClearWishlist(BuildContext context) async {
    final confirmed = await showNoireConfirmDialog(
      context,
      title: 'Clear Wishlist?',
      message: 'Are you sure you want to remove all saved items?',
      confirmLabel: 'Clear All',
    );
    if (confirmed == true && context.mounted) {
      context.read<WishlistCubit>().clearWishlist();
    }
  }

  void _addAllToCart(BuildContext context, List<ProductModel> items) {
    final cartCubit = context.read<CartCubit>();
    for (final product in items) {
      cartCubit.addToCart(product);
    }
    showNoireSnackBar(
      context,
      'Added ${items.length} item${items.length == 1 ? '' : 's'} to cart!',
      icon: Icons.shopping_bag_rounded,
    );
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
            right: -70,
            size: 260,
            color: AppColors.violet,
            opacity: 0.18,
          ),
          SafeArea(
            bottom: false,
            child: BlocBuilder<WishlistCubit, WishlistState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ─── Header ──────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Wishlist',
                                  style: GoogleFonts.outfit(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.4,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.items.isEmpty
                                      ? 'Your saved items will appear here'
                                      : '${state.items.length} saved item${state.items.length == 1 ? '' : 's'} ready to shop',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    color: AppColors.mutedOf(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (state.items.isNotEmpty) ...[
                            Material(
                              color: AppColors.cardOf(context),
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () =>
                                    _addAllToCart(context, state.items),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.borderOf(context),
                                    ),
                                  ),
                                  child: Text(
                                    'Add all to cart',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textOf(context),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            NoireCircleIconButton(
                              icon: Icons.delete_sweep_outlined,
                              size: 38,
                              iconSize: 18,
                              iconColor: AppColors.dangerTextOf(context),
                              onTap: () => _confirmClearWishlist(context),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // ─── Body ────────────────────────────────────────────────
                    if (state.items.isEmpty)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 84),
                          child: EmptyStateWidget(
                            icon: Icons.favorite_border_rounded,
                            title: 'Your Wishlist is Empty',
                            subtitle:
                                'Explore products and tap the heart icon to save your favorite items for later.',
                            action: SizedBox(
                              width: 210,
                              child: CustomButton(
                                label: 'Explore Products',
                                icon: Icons.shopping_bag_outlined,
                                onPressed: onExplorePressed,
                                height: 48,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            6,
                            16,
                            MediaQuery.of(context).padding.bottom + 108,
                          ),
                          itemCount: state.items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final product = state.items[index];
                            return _WishlistItemCard(product: product);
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

class _WishlistItemCard extends StatelessWidget {
  const _WishlistItemCard({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return NoireCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 18,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: 82,
              height: 82,
              color: isDark
                  ? const Color(0xFFEBE6DF)
                  : AppColors.lightSurfaceVariant,
              child: CachedNetworkImage(
                imageUrl: product.thumbnail,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.brand.isNotEmpty)
                            Text(
                              product.brand.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.7,
                                color: AppColors.mutedOf(context),
                              ),
                            ),
                          const SizedBox(height: 2),
                          Text(
                            product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => context
                          .read<WishlistCubit>()
                          .removeFromWishlist(product.id),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 20,
                          color: AppColors.dangerTextOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () {
                          context.read<CartCubit>().addToCart(product);
                          context
                              .read<WishlistCubit>()
                              .removeFromWishlist(product.id);
                          showNoireSnackBar(
                            context,
                            'Moved ${product.title} to cart!',
                            icon: Icons.shopping_bag_rounded,
                          );
                        },
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Move to Cart',
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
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
