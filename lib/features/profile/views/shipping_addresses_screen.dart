// lib/features/profile/views/shipping_addresses_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/noire_widgets.dart';

/// Shipping addresses screen matching `newui/shipping_addresses_noire`.
/// Keeps existing local address list management intact.
class ShippingAddressesScreen extends StatefulWidget {
  const ShippingAddressesScreen({super.key});

  @override
  State<ShippingAddressesScreen> createState() =>
      _ShippingAddressesScreenState();
}

class _ShippingAddressesScreenState extends State<ShippingAddressesScreen> {
  int _selectedAddressIndex = 0;

  final List<Map<String, String>> _addresses = [
    {
      'title': 'Home',
      'name': 'John Doe',
      'street': '123 Tech Avenue, Building 4B',
      'city': 'San Francisco, CA 94107',
      'phone': '+1 (555) 234-5678',
    },
    {
      'title': 'Office',
      'name': 'John Doe',
      'street': '500 Innovation Way, Suite 300',
      'city': 'Palo Alto, CA 94301',
      'phone': '+1 (555) 987-6543',
    },
  ];

  void _openAddressSheet({int? editIndex}) {
    final existing = editIndex != null ? _addresses[editIndex] : null;
    final titleController = TextEditingController(text: existing?['title'] ?? '');
    final nameController = TextEditingController(text: existing?['name'] ?? '');
    final streetController =
        TextEditingController(text: existing?['street'] ?? '');
    final cityController = TextEditingController(text: existing?['city'] ?? '');
    final phoneController = TextEditingController(text: existing?['phone'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.bgOf(ctx),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: AppColors.borderOf(ctx))),
            ),
            child: SingleChildScrollView(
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
                    editIndex != null ? 'Edit Address' : 'Add New Address',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOf(ctx),
                    ),
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    controller: titleController,
                    label: 'Label',
                    hint: 'Home, Office, etc.',
                    prefixIcon: Icons.label_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: nameController,
                    label: 'Recipient Full Name',
                    hint: 'Full name',
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: streetController,
                    label: 'Street Address',
                    hint: 'Street, building, apt',
                    prefixIcon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: cityController,
                    label: 'City, State, Zip',
                    hint: 'City, state, postal code',
                    prefixIcon: Icons.location_city_outlined,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: phoneController,
                    label: 'Phone Number',
                    hint: '+1 (555) 000-0000',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    label: editIndex != null ? 'Update Address' : 'Save Address',
                    onPressed: () {
                      if (titleController.text.isNotEmpty &&
                          streetController.text.isNotEmpty) {
                        final entry = {
                          'title': titleController.text.trim(),
                          'name': nameController.text.trim().isNotEmpty
                              ? nameController.text.trim()
                              : 'User',
                          'street': streetController.text.trim(),
                          'city': cityController.text.trim().isNotEmpty
                              ? cityController.text.trim()
                              : 'New York, NY',
                          'phone': phoneController.text.trim().isNotEmpty
                              ? phoneController.text.trim()
                              : '+1 (555) 000-0000',
                        };
                        setState(() {
                          if (editIndex != null) {
                            _addresses[editIndex] = entry;
                          } else {
                            _addresses.add(entry);
                          }
                        });
                        Navigator.pop(ctx);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _removeAddress(int index) {
    setState(() {
      _addresses.removeAt(index);
      if (_selectedAddressIndex >= _addresses.length) {
        _selectedAddressIndex = _addresses.isEmpty ? 0 : _addresses.length - 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentTextOf(context);
    final danger = AppColors.dangerTextOf(context);
    final muted = AppColors.mutedOf(context);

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
            bottom: false,
            child: Column(
              children: [
                const NoireHeader(title: 'Shipping Addresses'),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                    itemCount: _addresses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final address = _addresses[index];
                      final isDefault = _selectedAddressIndex == index;
                      final isOffice =
                          address['title']!.toLowerCase().contains('office') ||
                              address['title']!.toLowerCase().contains('work');

                      return NoireCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 18,
                        borderColor: isDefault
                            ? AppColors.primary.withValues(alpha: 0.8)
                            : null,
                        onTap: () =>
                            setState(() => _selectedAddressIndex = index),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isOffice
                                      ? Icons.apartment_rounded
                                      : Icons.home_outlined,
                                  size: 19,
                                  color: isDefault ? accent : muted,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    address['title']!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textOf(context),
                                    ),
                                  ),
                                ),
                                if (isDefault) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradient,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Default',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                GestureDetector(
                                  onTap: () =>
                                      _openAddressSheet(editIndex: index),
                                  child: Text(
                                    'Edit',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${address['name']} · ${address['phone']}',
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${address['street']}, ${address['city']}',
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 13,
                                height: 1.4,
                                color: muted,
                              ),
                            ),
                            if (!isDefault) ...[
                              const SizedBox(height: 14),
                              Divider(color: AppColors.borderOf(context)),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: () => setState(
                                      () => _selectedAddressIndex = index,
                                    ),
                                    child: Text(
                                      'Set as Default',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _removeAddress(index),
                                    child: Text(
                                      'Remove',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Add Button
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
                label: 'Add New Address',
                icon: Icons.add_location_alt_outlined,
                onPressed: () => _openAddressSheet(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
