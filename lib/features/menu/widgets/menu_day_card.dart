import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/menu_model.dart';
import '../../../core/utils/date_utils.dart';
import 'meal_row_widget.dart';

class MenuDayCard extends StatelessWidget {
  final String dateStr;
  final MenuModel? menu;
  final int morningRating;
  final int eveningRating;
  final Function(int rating)? onRateMorning;
  final Function(int rating)? onRateEvening;

  const MenuDayCard({
    super.key,
    required this.dateStr,
    this.menu,
    this.morningRating = 0,
    this.eveningRating = 0,
    this.onRateMorning,
    this.onRateEvening,
  });

  Map<String, dynamic> _getDateInfo(BuildContext context) {
    final colors = context.colors;
    final date = AppDateUtils.parseDbDate(dateStr);
    final today = DateTime.now();
    final todayStr = AppDateUtils.formatDateForDb(today);
    final tomorrowStr = AppDateUtils.formatDateForDb(
      today.add(const Duration(days: 1)),
    );

    String dayLabel = DateFormat('EEEE').format(date);
    String formattedDate = AppDateUtils.formatDisplayDate(date);

    String badgeText = 'Upcoming';
    Color badgeBg = colors.cardBorder;
    Color badgeTextCol = colors.text2;
    double opacity = 1.0;
    bool isToday = false;

    if (dateStr == todayStr) {
      badgeText = 'Today ✦';
      badgeBg = colors.yellowLight;
      badgeTextCol = colors.yellowDark;
      isToday = true;
    } else if (dateStr == tomorrowStr) {
      badgeText = 'Tomorrow';
      badgeBg = colors.orangeLight;
      badgeTextCol = colors.orange;
    } else if (date.isBefore(DateTime(today.year, today.month, today.day))) {
      badgeText = 'Past';
      badgeBg = colors.text3.withValues(alpha: 0.1);
      badgeTextCol = colors.text3;
      opacity = 0.7; // Faint opacity for past days as requested
    }

    return {
      'dayLabel': dayLabel,
      'formattedDate': formattedDate,
      'badgeText': badgeText,
      'badgeBg': badgeBg,
      'badgeTextCol': badgeTextCol,
      'opacity': opacity,
      'isToday': isToday,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dateInfo = _getDateInfo(context);

    final String dayLabel = dateInfo['dayLabel'];
    final String formattedDate = dateInfo['formattedDate'];
    final String badgeText = dateInfo['badgeText'];
    final Color badgeBg = dateInfo['badgeBg'];
    final Color badgeTextCol = dateInfo['badgeTextCol'];
    final double opacity = dateInfo['opacity'];
    final bool isToday = dateInfo['isToday'];

    final morningItemsText = menu?.morningItems.join(', ') ?? '';
    final eveningItemsText = menu?.eveningItems.join(', ') ?? '';

    return Opacity(
      opacity: opacity,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isToday ? colors.yellow : colors.cardBorder,
            width: isToday ? 1.5 : 1.0,
          ),
          boxShadow: colors.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayLabel,
                      style: AppTextStyles.headingSmall(
                        context,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      formattedDate,
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeText,
                    style: AppTextStyles.caption(
                      context,
                      color: badgeTextCol,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Morning row
            MealRowWidget(
              emoji: '🌅',
              mealName: 'Breakfast (Morning)',
              itemsText: menu?.morningLabel ?? morningItemsText,
              rating: morningRating,
              onRate: onRateMorning,
              showRating: badgeText == 'Today ✦' || badgeText == 'Past',
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14.0),
              child: Divider(height: 1),
            ),
            // Evening row
            MealRowWidget(
              emoji: '🌙',
              mealName: 'Dinner (Evening)',
              itemsText: menu?.eveningLabel ?? eveningItemsText,
              rating: eveningRating,
              onRate: onRateEvening,
              showRating: badgeText == 'Today ✦' || badgeText == 'Past',
            ),
          ],
        ),
      ),
    );
  }
}
