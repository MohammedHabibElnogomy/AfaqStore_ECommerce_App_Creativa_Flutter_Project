// lib/features/product/views/product_detail_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/product_service.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../wishlist/cubit/wishlist_cubit.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';

/// Product detail screen matching `newui/product_details_noire`.
/// Preserves real DummyJSON product details, reviews, wishlist, and cart logic.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProductCubit(context.read<ProductService>())..loadProduct(product.id),
      child: _ProductDetailView(initialProduct: product),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.initialProduct});

  final ProductModel initialProduct;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final muted = AppColors.mutedOf(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          final product =
              state is ProductLoaded ? state.product : widget.initialProduct;
          final reviews =
              state is ProductLoaded ? state.reviews : <ReviewModel>[];
          final hasDiscount = product.discountPercentage >= 1;
          final originalPrice = hasDiscount
              ? product.price / (1 - (product.discountPercentage / 100))
              : product.price;

          return Stack(
            children: [
              const NoireAmbientGlow(
                top: -80,
                right: -60,
                size: 270,
                color: AppColors.violet,
                opacity: 0.22,
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // ─── Contextual Header ──────────────────────────────────
                    NoireHeader(
                      title: 'Product Details',
                      trailing: BlocBuilder<WishlistCubit, WishlistState>(
                        builder: (context, wishlistState) {
                          final isWishlisted =
                              wishlistState.isFavorite(product.id);
                          return NoireCircleIconButton(
                            icon: isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            iconColor: isWishlisted
                                ? AppColors.coralLight
                                : AppColors.textOf(context),
                            onTap: () => context
                                .read<WishlistCubit>()
                                .toggleWishlist(product),
                          );
                        },
                      ),
                    ),

                    // ─── Scrollable Body ────────────────────────────────────
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hero Image Carousel
                            _buildHeroImage(product, isDark, hasDiscount),
                            const SizedBox(height: 18),

                            // Brand + Rating Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (product.brand.isNotEmpty)
                                  Flexible(
                                    child: Text(
                                      product.brand.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                        color: accent,
                                      ),
                                    ),
                                  )
                                else
                                  Flexible(
                                    child: Text(
                                      product.category.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: AppColors.star,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      product.rating.toStringAsFixed(1),
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textOf(context),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '(${reviews.length} reviews)',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            // Title
                            Text(
                              product.title,
                              style: GoogleFonts.outfit(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                height: 1.2,
                                color: AppColors.textOf(context),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Price Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                                if (hasDiscount) ...[
                                  const SizedBox(width: 10),
                                  Text(
                                    '\$${originalPrice.toStringAsFixed(2)}',
                                    style: GoogleFonts.outfit(
                                      fontSize: 15,
                                      color: muted,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: muted,
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            const SizedBox(height: 18),

                            // 3 Mini Info Cards (real product attributes)
                            Row(
                              children: [
                                Expanded(
                                  child: _SpecCard(
                                    icon: Icons.inventory_2_outlined,
                                    value: product.stock > 0
                                        ? '${product.stock}'
                                        : '0',
                                    label: product.stock > 0
                                        ? 'In Stock'
                                        : 'Sold Out',
                                    valueColor: product.stock > 0
                                        ? AppColors.textOf(context)
                                        : AppColors.dangerTextOf(context),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _SpecCard(
                                    icon: Icons.star_outline_rounded,
                                    value: product.rating.toStringAsFixed(1),
                                    label: 'Avg Rating',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: _SpecCard(
                                    icon: Icons.local_shipping_outlined,
                                    value: 'Free',
                                    label: '2-day ship',
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),

                            // Overview
                            Text(
                              'Overview',
                              style: GoogleFonts.outfit(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.description,
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 14,
                                height: 1.55,
                                color: muted,
                              ),
                            ),

                            const SizedBox(height: 26),

                            // Reviews
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Customer Reviews',
                                  style: GoogleFonts.outfit(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                                Text(
                                  '${reviews.length} total',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 12.5,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            if (state is ProductLoading)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: LoadingWidget(),
                              )
                            else if (reviews.isEmpty)
                              NoireCard(
                                child: Center(
                                  child: Text(
                                    'No reviews yet for this product.',
                                    style: GoogleFonts.hankenGrotesk(
                                      color: muted,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...reviews.map((r) => _ReviewCard(review: r)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ─── Fixed Bottom CTA Bar ────────────────────────────────────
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
                    label: product.stock > 0
                        ? 'Add to Cart — \$${product.price.toStringAsFixed(2)}'
                        : 'Out of Stock',
                    icon: Icons.shopping_bag_outlined,
                    onPressed: product.stock > 0
                        ? () {
                            context.read<CartCubit>().addToCart(product);
                            showNoireSnackBar(
                              context,
                              '${product.title} added to cart!',
                              icon: Icons.shopping_bag_rounded,
                            );
                          }
                        : null,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroImage(
    ProductModel product,
    bool isDark,
    bool hasDiscount,
  ) {
    final images =
        product.images.isNotEmpty ? product.images : [product.thumbnail];

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.04,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: isDark
                      ? const Color(0xFFEBE6DF)
                      : AppColors.lightSurfaceVariant,
                  child: PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (i) =>
                        setState(() => _selectedImageIndex = i),
                    itemBuilder: (context, index) {
                      return CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.contain,
                        placeholder: (_, __) => Container(
                          color: AppColors.cardHighOf(context),
                          child: const Center(child: LoadingWidget()),
                        ),
                        errorWidget: (_, __, ___) => Icon(
                          Icons.broken_image_outlined,
                          size: 48,
                          color: AppColors.mutedOf(context),
                        ),
                      );
                    },
                  ),
                ),
                if (hasDiscount)
                  Positioned(
                    bottom: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (i) {
              final active = i == _selectedImageIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 20 : 6,
                height: 5,
                decoration: BoxDecoration(
                  gradient: active ? AppColors.brandGradient : null,
                  color: active ? null : AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _SpecCard extends StatelessWidget {
  const _SpecCard({
    required this.icon,
    required this.value,
    required this.label,
    this.valueColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return NoireCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColors.accentTextOf(context)),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textOf(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final initial = review.reviewerName.isNotEmpty
        ? review.reviewerName[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NoireCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradientDiagonal,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.reviewerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textOf(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      RatingBarIndicator(
                        rating: review.rating.toDouble(),
                        itemBuilder: (_, __) => const Icon(
                          Icons.star_rounded,
                          color: AppColors.star,
                        ),
                        itemCount: 5,
                        itemSize: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              review.comment,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 13,
                height: 1.48,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
