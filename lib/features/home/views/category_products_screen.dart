// lib/features/home/views/category_products_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/product_model.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'widgets/category_chip.dart';
import 'widgets/product_card.dart';

enum _ProductSort { featured, priceLowHigh, priceHighLow, topRated }

/// New screen matching `newui/category_products_noire`.
/// Displays filtered products by category with in-memory UI sorting.
class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({
    super.key,
    this.initialCategory = 'all',
  });

  final String initialCategory;

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  late String _selectedCategory;
  _ProductSort _sort = _ProductSort.featured;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  List<ProductModel> _applyFilterAndSort(List<ProductModel> allProducts) {
    final filtered = _selectedCategory == 'all'
        ? List<ProductModel>.from(allProducts)
        : allProducts
            .where((p) =>
                p.category.toLowerCase() == _selectedCategory.toLowerCase())
            .toList();

    switch (_sort) {
      case _ProductSort.priceLowHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case _ProductSort.priceHighLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case _ProductSort.topRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case _ProductSort.featured:
        break;
    }
    return filtered;
  }

  void _showSortSheet() {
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
          border: Border(
            top: BorderSide(color: AppColors.borderOf(ctx)),
          ),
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
              'Sort Products',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textOf(ctx),
              ),
            ),
            const SizedBox(height: 12),
            _SortOption(
              label: 'Featured',
              icon: Icons.auto_awesome_rounded,
              selected: _sort == _ProductSort.featured,
              onTap: () {
                setState(() => _sort = _ProductSort.featured);
                Navigator.pop(ctx);
              },
            ),
            _SortOption(
              label: 'Price: Low to High',
              icon: Icons.arrow_upward_rounded,
              selected: _sort == _ProductSort.priceLowHigh,
              onTap: () {
                setState(() => _sort = _ProductSort.priceLowHigh);
                Navigator.pop(ctx);
              },
            ),
            _SortOption(
              label: 'Price: High to Low',
              icon: Icons.arrow_downward_rounded,
              selected: _sort == _ProductSort.priceHighLow,
              onTap: () {
                setState(() => _sort = _ProductSort.priceHighLow);
                Navigator.pop(ctx);
              },
            ),
            _SortOption(
              label: 'Top Rated',
              icon: Icons.star_rounded,
              selected: _sort == _ProductSort.topRated,
              onTap: () {
                setState(() => _sort = _ProductSort.topRated);
                Navigator.pop(ctx);
              },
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
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeLoading) {
                  return Column(
                    children: [
                      NoireHeader(
                        title: _selectedCategory == 'all'
                            ? 'All Products'
                            : formatCategoryLabel(_selectedCategory),
                      ),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: ProductGridShimmer(),
                        ),
                      ),
                    ],
                  );
                }

                if (state is HomeError) {
                  return Column(
                    children: [
                      const NoireHeader(title: 'Products'),
                      Expanded(
                        child: AppErrorWidget(
                          message: state.message,
                          onRetry: () =>
                              context.read<HomeCubit>().loadProducts(),
                        ),
                      ),
                    ],
                  );
                }

                if (state is! HomeLoaded) {
                  return const Column(
                    children: [
                      NoireHeader(title: 'Products'),
                      Expanded(child: LoadingWidget()),
                    ],
                  );
                }

                final products = _applyFilterAndSort(state.allProducts);
                final title = _selectedCategory == 'all'
                    ? 'All Products'
                    : formatCategoryLabel(_selectedCategory);

                return Column(
                  children: [
                    NoireHeader(
                      title: title,
                      subtitle:
                          '${products.length} product${products.length == 1 ? '' : 's'}',
                      trailing: NoireCircleIconButton(
                        icon: Icons.tune_rounded,
                        onTap: _showSortSheet,
                      ),
                    ),

                    // Category Filter Pills
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = state.categories[index];
                          return NoireFilterPill(
                            label: formatCategoryLabel(cat),
                            isSelected: _selectedCategory == cat,
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Products Grid
                    Expanded(
                      child: products.isEmpty
                          ? const EmptyStateWidget(
                              icon: Icons.inventory_2_outlined,
                              title: 'No products found',
                              subtitle:
                                  'Try selecting a different category filter.',
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.68,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: products.length,
                              itemBuilder: (context, index) {
                                return ProductCard(product: products[index]);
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

class _SortOption extends StatelessWidget {
  const _SortOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(
        icon,
        size: 20,
        color: selected ? accent : AppColors.mutedOf(context),
      ),
      title: Text(
        label,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 15,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? accent : AppColors.textOf(context),
        ),
      ),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: accent, size: 20)
          : null,
    );
  }
}
