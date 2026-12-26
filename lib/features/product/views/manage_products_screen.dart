// lib/features/product/views/manage_products_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/noire_widgets.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/product_service.dart';
import '../../home/views/widgets/category_chip.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';

/// Product Management screen matching `newui/product_management_noire`.
/// Preserves existing ManageProductsCubit (load / add / delete) via DummyJSON API.
class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManageProductsCubit(context.read<ProductService>())
        ..loadProducts(),
      child: const _ManageProductsView(),
    );
  }
}

class _ManageProductsView extends StatefulWidget {
  const _ManageProductsView();

  @override
  State<_ManageProductsView> createState() => _ManageProductsViewState();
}

class _ManageProductsViewState extends State<_ManageProductsView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();

  String _stockFilter = 'All';
  bool _isAddSheetOpen = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _categoryCtrl.dispose();
    _brandCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddProductSheet(BuildContext ctx) async {
    _isAddSheetOpen = true;
    await showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: ctx.read<ManageProductsCubit>(),
        child: _AddProductSheet(
          formKey: _formKey,
          titleCtrl: _titleCtrl,
          priceCtrl: _priceCtrl,
          descCtrl: _descCtrl,
          categoryCtrl: _categoryCtrl,
          brandCtrl: _brandCtrl,
        ),
      ),
    );
    _isAddSheetOpen = false;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    int id,
    String title,
  ) async {
    final confirmed = await showNoireConfirmDialog(
      context,
      title: 'Delete Product',
      message: 'Remove "$title" from the catalog?',
      confirmLabel: 'Delete',
    );
    if (confirmed == true && context.mounted) {
      context.read<ManageProductsCubit>().deleteProduct(id);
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
            top: -90,
            right: -60,
            size: 240,
            color: AppColors.violet,
            opacity: 0.18,
          ),
          SafeArea(
            child: Column(
              children: [
                // ─── Header with Gradient + Add Pill ───────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      NoireCircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Product Management',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textOf(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => _showAddProductSheet(context),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.brandGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Add',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Content ────────────────────────────────────────────────
                Expanded(
                  child:
                      BlocConsumer<ManageProductsCubit, ManageProductsState>(
                    listener: (context, state) {
                      if (state is ManageProductsActionSuccess) {
                        if (_isAddSheetOpen &&
                            Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                          _titleCtrl.clear();
                          _priceCtrl.clear();
                          _descCtrl.clear();
                          _categoryCtrl.clear();
                          _brandCtrl.clear();
                        }
                        showNoireSnackBar(context, state.message);
                      } else if (state is ManageProductsError) {
                        showNoireSnackBar(
                          context,
                          state.message,
                          isError: true,
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is ManageProductsLoading) {
                        return const LoadingWidget();
                      }

                      List<ProductModel> products = [];
                      if (state is ManageProductsLoaded) {
                        products = state.products;
                      }
                      if (state is ManageProductsActionSuccess) {
                        products = state.products;
                      }

                      if (products.isEmpty) {
                        return EmptyStateWidget(
                          icon: Icons.inventory_2_outlined,
                          title: 'No Products',
                          subtitle: 'Tap + Add to create a product.',
                          action: SizedBox(
                            width: 180,
                            child: CustomButton(
                              label: 'Add Product',
                              icon: Icons.add_rounded,
                              onPressed: () => _showAddProductSheet(context),
                              height: 48,
                            ),
                          ),
                        );
                      }

                      // Compute REAL stats from loaded products
                      final lowStockCount =
                          products.where((p) => p.stock < 10).length;
                      final avgPrice = products.fold<double>(
                            0,
                            (sum, p) => sum + p.price,
                          ) /
                          products.length;

                      final filtered = _stockFilter == 'All'
                          ? products
                          : (_stockFilter == 'Low Stock'
                              ? products.where((p) => p.stock < 10).toList()
                              : products.where((p) => p.stock >= 10).toList());

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        children: [
                          // 3-Column Real KPI Row
                          Row(
                            children: [
                              Expanded(
                                child: _KpiCard(
                                  value: '${products.length}',
                                  label: 'Active',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _KpiCard(
                                  value: '$lowStockCount',
                                  label: 'Low Stock',
                                  valueColor: danger,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _KpiCard(
                                  value: '\$${avgPrice.toStringAsFixed(0)}',
                                  label: 'Avg Price',
                                  valueColor: accent,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Filter Pills
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                NoireFilterPill(
                                  label: 'All (${products.length})',
                                  isSelected: _stockFilter == 'All',
                                  onTap: () =>
                                      setState(() => _stockFilter = 'All'),
                                ),
                                const SizedBox(width: 8),
                                NoireFilterPill(
                                  label: 'In Stock',
                                  isSelected: _stockFilter == 'In Stock',
                                  onTap: () =>
                                      setState(() => _stockFilter = 'In Stock'),
                                ),
                                const SizedBox(width: 8),
                                NoireFilterPill(
                                  label: 'Low Stock',
                                  isSelected: _stockFilter == 'Low Stock',
                                  onTap: () => setState(
                                    () => _stockFilter = 'Low Stock',
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Product Rows
                          if (filtered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: EmptyStateWidget(
                                icon: Icons.filter_list_off_rounded,
                                title: 'No matching products',
                                subtitle: 'Try another stock filter.',
                              ),
                            )
                          else
                            ...filtered.map(
                              (product) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _ManageProductRow(
                                  product: product,
                                  onEdit: () => showNoireSnackBar(
                                    context,
                                    'Editing existing products is not supported by the current API.',
                                    icon: Icons.info_outline_rounded,
                                  ),
                                  onDelete: () => _confirmDelete(
                                    context,
                                    product.id,
                                    product.title,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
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

class _KpiCard extends StatelessWidget {
  const _KpiCard({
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
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      borderRadius: 16,
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 19,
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

class _ManageProductRow extends StatelessWidget {
  const _ManageProductRow({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.stock < 10;
    final isDark = AppColors.isDark(context);
    final danger = AppColors.dangerTextOf(context);
    final accent = AppColors.accentTextOf(context);

    return NoireCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 18,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 66,
              height: 66,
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
                  children: [
                    Expanded(
                      child: Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOf(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isLowStock
                            ? '${formatCategoryLabel(product.category)} · ${product.stock} left'
                            : '${formatCategoryLabel(product.category)} · ${product.stock} in stock',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 12,
                          color: isLowStock
                              ? danger
                              : AppColors.mutedOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _SmallCircleAction(
                      icon: Icons.edit_outlined,
                      iconColor: accent,
                      onTap: onEdit,
                    ),
                    const SizedBox(width: 6),
                    _SmallCircleAction(
                      icon: Icons.delete_outline_rounded,
                      iconColor: danger,
                      onTap: onDelete,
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

class _SmallCircleAction extends StatelessWidget {
  const _SmallCircleAction({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardHighOf(context),
      shape: CircleBorder(
        side: BorderSide(color: AppColors.borderOf(context)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 16, color: iconColor),
        ),
      ),
    );
  }
}

/// Bottom sheet form for adding a new product, styled in Noire Coral-Violet.
class _AddProductSheet extends StatelessWidget {
  const _AddProductSheet({
    required this.formKey,
    required this.titleCtrl,
    required this.priceCtrl,
    required this.descCtrl,
    required this.categoryCtrl,
    required this.brandCtrl,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleCtrl;
  final TextEditingController priceCtrl;
  final TextEditingController descCtrl;
  final TextEditingController categoryCtrl;
  final TextEditingController brandCtrl;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: AppColors.bgOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.borderOf(context))),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Add New Product',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOf(context),
                ),
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: titleCtrl,
                label: 'Product Title',
                hint: 'e.g. Wireless ANC Headphones',
                prefixIcon: Icons.label_outline_rounded,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: priceCtrl,
                label: 'Price (\$)',
                hint: '0.00',
                prefixIcon: Icons.attach_money_rounded,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Invalid price';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: brandCtrl,
                label: 'Brand',
                hint: 'e.g. Nexo Audio',
                prefixIcon: Icons.business_outlined,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: categoryCtrl,
                label: 'Category',
                hint: 'e.g. electronics',
                prefixIcon: Icons.category_outlined,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: descCtrl,
                label: 'Description',
                hint: 'Short overview of the product...',
                prefixIcon: Icons.description_outlined,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 22),
              BlocBuilder<ManageProductsCubit, ManageProductsState>(
                builder: (context, state) {
                  return CustomButton(
                    label: 'Save Product',
                    icon: Icons.save_rounded,
                    isLoading: state is ManageProductsLoading,
                    onPressed: () {
                      if (formKey.currentState?.validate() ?? false) {
                        context.read<ManageProductsCubit>().addProduct(
                              title: titleCtrl.text,
                              price: double.parse(priceCtrl.text),
                              description: descCtrl.text,
                              category: categoryCtrl.text,
                              brand: brandCtrl.text,
                            );
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
