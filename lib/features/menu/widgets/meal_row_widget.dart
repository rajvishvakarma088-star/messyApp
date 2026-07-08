import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import 'star_rating_widget.dart';

class MealRowWidget extends StatelessWidget {
  final String emoji;
  final String mealName;
  final String itemsText;
  final int rating;
  final Function(int)? onRate;
  final bool showRating;

  const MealRowWidget({
    super.key,
    required this.emoji,
    required this.mealName,
    required this.itemsText,
    required this.rating,
    this.onRate,
    this.showRating = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mealName,
                style: AppTextStyles.caption(
                  context,
                  color: colors.text3,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                itemsText.isNotEmpty
                    ? itemsText
                    : 'No menu items configured yet.',
                style: AppTextStyles.bodyLarge(context, color: colors.text),
              ),
              if (showRating) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      onRate != null ? 'Your Rate: ' : 'Rating: ',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                    StarRatingWidget(
                      rating: rating,
                      starSize: 16,
                      onRatingSelected: onRate,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
