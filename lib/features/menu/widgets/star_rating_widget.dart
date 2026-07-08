import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StarRatingWidget extends StatelessWidget {
  final int rating;
  final Function(int)? onRatingSelected;
  final double starSize;

  const StarRatingWidget({
    super.key,
    required this.rating,
    this.onRatingSelected,
    this.starSize = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final isFilled = starValue <= rating;

        return GestureDetector(
          onTap: onRatingSelected != null
              ? () => onRatingSelected!(starValue)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: Icon(
              isFilled ? Icons.star : Icons.star_border,
              color: isFilled ? colors.yellow : colors.text3.withValues(alpha: 0.4),
              size: starSize,
            ),
          ),
        );
      }),
    );
  }
}
