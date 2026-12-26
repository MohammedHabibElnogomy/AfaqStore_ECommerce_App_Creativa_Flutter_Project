// lib/features/home/views/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'category_products_screen.dart';
import 'widgets/category_chip.dart';
import 'widgets/product_card.dart';
import 'widgets/promo_banner.dart';

/// Main Home screen matching `newui/storehub_home_noire_coral_violet`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomeCubit>();
    if (cubit.state is HomeInitial) {
      cubit.loadProducts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategoryProducts(String category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(initialCategory: category),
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
            top: -100,
            left: -70,
            right: null,
            size: 260,
            color: AppColors.coral,
            opacity: 0.14,
          ),
          const NoireAmbientGlow(
            top: -90,
            right: -70,
            size: 260,
            color: AppColors.violet,
            opacity: 0.18,
          ),
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.cardOf(context),
              onRefresh: () => context.read<HomeCubit>().loadProducts(),
              child: CustomScrollView(
                slivers: [
                  // ─── Header ────────────────────────────────────────────────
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
                          : '';
                      final emailPrefix =
                          email.contains('@') ? email.split('@').first : '';
                      final displayName = rawName ??
                          (emailPrefix.isNotEmpty ? emailPrefix : 'Shopper');

                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                          child: Row(
                            children: [
                              // Gradient Avatar
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  gradient: AppColors.brandGradientDiagonal,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    displayName.isNotEmpty
                                        ? displayName[0].toUpperCase()
                                        : 'U',
                                    style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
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
                                      AppStrings.hello,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 12,
                                        color: AppColors.mutedOf(context),
                                      ),
                                    ),
                                    Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              NoireCircleIconButton(
                                icon: Icons.notifications_none_rounded,
                                showBadgeDot: true,
                                onTap: () => showNoireSnackBar(
                                  context,
                                  'No new notifications right now.',
                                  icon: Icons.notifications_none_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // ─── Search Bar + Filter Button ────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.cardOf(context),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: context.read<HomeCubit>().search,
                                style: GoogleFonts.hankenGrotesk(
                                  fontSize: 14,
                                  color: AppColors.textOf(context),
                                ),
                                decoration: InputDecoration(
                                  filled: false,
                                  hintText: AppStrings.searchProducts,
                                  hintStyle: GoogleFonts.hankenGrotesk(
                                    fontSize: 13.5,
                                    color: AppColors.mutedOf(context),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: AppColors.mutedOf(context),
                                    size: 20,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                    horizontal: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          BlocBuilder<HomeCubit, HomeState>(
                            builder: (context, state) {
                              final selectedCat = state is HomeLoaded
                                  ? state.selectedCategory
                                  : 'all';
                              return Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () =>
                                      _openCategoryProducts(selectedCat),
                                  child: Ink(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradientDiagonal,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.violet
                                              .withValues(alpha: 0.30),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.tune_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ─── Content States ────────────────────────────────────────
                  BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, state) {
                      if (state is HomeLoading) {
                        return const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(top: 22),
                            child: Column(
                              children: [
                                PromoBannerCarousel(),
                                SizedBox(height: 24),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: ProductGridShimmer(),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (state is HomeError) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppErrorWidget(
                            message: state.message,
                            onRetry: () =>
                                context.read<HomeCubit>().loadProducts(),
                          ),
                        );
                      }

                      if (state is HomeLoaded) {
                        return SliverList(
                          delegate: SliverChildListDelegate([
                            // ─── Category Pills ───────────────────────────────
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 40,
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                scrollDirection: Axis.horizontal,
                                itemCount: state.categories.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final cat = state.categories[index];
                                  return CategoryChip(
                                    category: cat,
                                    isSelected: state.selectedCategory == cat,
                                    onTap: () => context
                                        .read<HomeCubit>()
                                        .filterByCategory(cat),
                                  );
                                },
                              ),
                            ),

                            // ─── Promo Banner Carousel ────────────────────────
                            const SizedBox(height: 20),
                            PromoBannerCarousel(
                              onBannerTap: () => _openCategoryProducts('all'),
                            ),

                            // ─── Section Header ───────────────────────────────
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 22, 16, 14),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppStrings.popularProducts,
                                    style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textOf(context),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _openCategoryProducts(
                                      state.selectedCategory,
                                    ),
                                    child: Text(
                                      AppStrings.seeAll,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.accentTextOf(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ─── Product Grid ─────────────────────────────────
                            if (state.filteredProducts.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: EmptyStateWidget(
                                  icon: Icons.search_off_rounded,
                                  title: 'No products found',
                                  subtitle:
                                      'Try a different search term or category.',
                                ),
                              )
                            else
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  MediaQuery.of(context).padding.bottom + 108,
                                ),
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.68,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                                  itemCount: state.filteredProducts.length,
                                  itemBuilder: (context, index) {
                                    return ProductCard(
                                      product: state.filteredProducts[index],
                                    );
                                  },
                                ),
                              ),
                          ]),
                        );
                      }

                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    },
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
