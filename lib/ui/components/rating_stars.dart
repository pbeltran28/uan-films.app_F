import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Componente de estrellas de calificación
class RatingStars extends StatelessWidget {
  final double rating;
  final int maxStars;
  final double size;
  final bool interactive;
  final ValueChanged<int>? onRatingChanged;

  const RatingStars({
    super.key,
    required this.rating,
    this.maxStars = 5,
    this.size = 24,
    this.interactive = false,
    this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (index) {
        final starNumber = index + 1;
        final isFilled = starNumber <= rating;

        if (interactive) {
          return GestureDetector(
            onTap: () => onRatingChanged?.call(starNumber),
            child: Icon(
              isFilled ? Icons.star : Icons.star_border,
              color: isFilled ? AppColors.starFilled : AppColors.starEmpty,
              size: size,
            ),
          );
        }

        return Icon(
          isFilled ? Icons.star : Icons.star_border,
          color: isFilled ? AppColors.starFilled : AppColors.starEmpty,
          size: size,
        );
      }),
    );
  }
}

