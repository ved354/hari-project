import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants/app_colors.dart';
import '../models/promotion_model.dart';

class BannerSlider extends StatefulWidget {
  final List<PromotionModel> promotions;
  final Function(PromotionModel)? onTap;

  const BannerSlider({
    super.key,
    required this.promotions,
    this.onTap,
  });

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.promotions.isEmpty) {
      return _buildPlaceholderBanner();
    }

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.promotions.length,
          itemBuilder: (context, index, _) {
            final promo = widget.promotions[index];
            return GestureDetector(
              onTap: () => widget.onTap?.call(promo),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Banner image
                      promo.bannerUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: promo.bannerUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                decoration: const BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  _buildPromoOverlay(promo),
                            )
                          : _buildPromoOverlay(promo),

                      // Title overlay
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.7),
                                Colors.transparent,
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                promo.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (promo.discountPercent > 0)
                                Text(
                                  '${promo.discountPercent}% OFF',
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            enlargeCenterPage: true,
            viewportFraction: 0.92,
            onPageChanged: (index, reason) {
              setState(() => _currentIndex = index);
            },
          ),
        ),
        const SizedBox(height: 12),

        // Page indicator dots
        AnimatedSmoothIndicator(
          activeIndex: _currentIndex,
          count: widget.promotions.length,
          effect: const WormEffect(
            dotWidth: 8,
            dotHeight: 8,
            spacing: 6,
            activeDotColor: AppColors.primary,
            dotColor: AppColors.divider,
          ),
        ),
      ],
    );
  }

  Widget _buildPromoOverlay(PromotionModel promo) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_offer, color: AppColors.goldLight, size: 36),
            const SizedBox(height: 8),
            Text(
              promo.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (promo.discountPercent > 0) ...[
              const SizedBox(height: 4),
              Text(
                '${promo.discountPercent}% OFF',
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderBanner() {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront, color: AppColors.goldLight, size: 48),
            SizedBox(height: 8),
            Text(
              'Suresh Handlooms',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Tradition Woven with Love',
              style: TextStyle(
                color: AppColors.goldLight,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
