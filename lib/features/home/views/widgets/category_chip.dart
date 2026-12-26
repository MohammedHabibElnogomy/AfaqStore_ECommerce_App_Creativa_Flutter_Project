// lib/features/home/views/widgets/category_chip.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Maps category slugs to display icons.
IconData _categoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'all':
      return Icons.grid_view_rounded;
    case 'smartphones':
    case 'mobile-accessories':
      return Icons.smartphone_rounded;
    case 'laptops':
    case 'tablets':
      return Icons.laptop_rounded;
    case 'electronics':
      return Icons.devices_rounded;
    case 'fragrances':
    case 'beauty':
    case 'skin-care':
      return Icons.auto_awesome_rounded;
    case 'groceries':
      return Icons.local_grocery_store_rounded;
    case 'home-decoration':
    case 'furniture':
    case 'kitchen-accessories':
      return Icons.weekend_outlined;
    case 'womens-clothing':
    case 'mens-shirts':
    case 'tops':
    case 'womens-dresses':
      return Icons.checkroom_rounded;
    case 'mens-shoes':
    case 'womens-shoes':
    case 'sports-accessories':
      return Icons.directions_run_rounded;
    case 'sunglasses':
    case 'womens-bags':
    case 'mens-watches':
    case 'womens-watches':
    case 'womens-jewellery':
      return Icons.watch_rounded;
    case 'automotive':
    case 'vehicle':
      return Icons.directions_car_outlined;
    case 'motorcycle':
      return Icons.two_wheeler_rounded;
    default:
      return Icons.category_outlined;
  }
}

/// Formats a category slug into a clean title-cased label.
String formatCategoryLabel(String category) {
  if (category.toLowerCase() == 'all') return 'All';
  return category
      .split('-')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// Horizontal pill category chip matching `newui/storehub_home_noire_coral_violet`.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final String category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOf(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.brandGradient : null,
            color: isSelected ? null : AppColors.cardOf(context),
            borderRadius: BorderRadius.circular(999),
            border: isSelected
                ? null
                : Border.all(color: AppColors.borderOf(context)),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.violet.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _categoryIcon(category),
                size: 16,
                color: isSelected ? Colors.white : muted,
              ),
              const SizedBox(width: 7),
              Text(
                formatCategoryLabel(category),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
