// lib/features/home/views/widgets/promo_banner.dart
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Data model for a single promotional banner.
class PromoBannerData {
  final String badge;
  final String title;
  final String subtitle;
  final LinearGradient darkGradient;
  final LinearGradient lightGradient;

  const PromoBannerData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.darkGradient,
    required this.lightGradient,
  });
}

/// Promotional banner carousel matching `newui/storehub_home_noire_coral_violet`.
class PromoBannerCarousel extends StatefulWidget {
  const PromoBannerCarousel({super.key, this.onBannerTap});

  final VoidCallback? onBannerTap;

  @override
  State<PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<PromoBannerCarousel> {
  int _currentIndex = 0;

  static const List<PromoBannerData> _banners = [
    PromoBannerData(
      badge: '40% OFF',
      title: 'Mega Tech Sale',
      subtitle: 'Up to 40% off headphones & wearables',
      darkGradient: AppColors.promoDarkGradient,
      lightGradient: LinearGradient(
        colors: [Color(0xFF3A1D2B), Color(0xFF331B49), Color(0xFF231A33)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    PromoBannerData(
      badge: 'NEW ARRIVALS',
      title: 'Style & Carry',
      subtitle: 'Explore curated everyday essentials',
      darkGradient: AppColors.promoAltGradient,
      lightGradient: LinearGradient(
        colors: [Color(0xFF281942), Color(0xFF3C1E52), Color(0xFF21172D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    PromoBannerData(
      badge: 'FREE SHIPPING',
      title: 'Home Essentials',
      subtitle: 'Free express delivery on orders over \$50',
      darkGradient: AppColors.promoCoralGradient,
      lightGradient: LinearGradient(
        colors: [Color(0xFF421D24), Color(0xFF331C3A), Color(0xFF22182C)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: _banners.length,
          options: CarouselOptions(
            height: 158,
            viewportFraction: 1.0,
            enableInfiniteScroll: true,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayCurve: Curves.easeInOut,
            onPageChanged: (i, _) => setState(() => _currentIndex = i),
          ),
          itemBuilder: (context, index, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _BannerCard(
                banner: _banners[index],
                onTap: widget.onBannerTap,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) {
            final active = i == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 22 : 6,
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
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, this.onTap});

  final PromoBannerData banner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            gradient: isDark ? banner.darkGradient : banner.lightGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.14),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Subtle Ambient Right Glow
              Positioned(
                right: -30,
                top: -20,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.coral.withValues(alpha: 0.25),
                        AppColors.violet.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Decorative Outlined Circle
              Positioned(
                right: 12,
                bottom: -24,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.violetLight.withValues(alpha: 0.22),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 4.5,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.brandGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              banner.badge,
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            banner.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            banner.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
