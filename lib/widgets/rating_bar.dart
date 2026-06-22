import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Star rating bar — both interactive (for input) and read-only modes
class RatingBar extends StatelessWidget {
  final double rating;
  final int maxRating;
  final double starSize;
  final bool interactive;
  final ValueChanged<int>? onRatingChanged;
  final Color filledColor;
  final Color emptyColor;

  const RatingBar({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.starSize = 20,
    this.interactive = false,
    this.onRatingChanged,
    this.filledColor = AppColors.starYellow,
    this.emptyColor = AppColors.divider,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starValue = index + 1;
        IconData icon;

        if (rating >= starValue) {
          icon = Icons.star;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }

        return GestureDetector(
          onTap: interactive ? () => onRatingChanged?.call(starValue) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              icon,
              size: starSize,
              color: rating >= starValue - 0.5 ? filledColor : emptyColor,
            ),
          ),
        );
      }),
    );
  }
}

/// Compact rating display with count
class RatingDisplay extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const RatingDisplay({
    super.key,
    required this.rating,
    this.reviewCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _getRatingColor(),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.star, size: 12, color: Colors.white),
            ],
          ),
        ),
        if (reviewCount > 0) ...[
          const SizedBox(width: 6),
          Text(
            '($reviewCount)',
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Color _getRatingColor() {
    if (rating >= 4.0) return AppColors.success;
    if (rating >= 3.0) return AppColors.warning;
    return AppColors.error;
  }
}
