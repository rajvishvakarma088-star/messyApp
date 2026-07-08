import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/menu_model.dart';
import '../../../models/attendance_record_model.dart';

class TodayMealRow extends StatelessWidget {
  final MenuModel? menu;
  final AttendanceRecordModel? attendance;
  final VoidCallback? onRateTap;

  const TodayMealRow({super.key, this.menu, this.attendance, this.onRateTap});

  Widget _buildStatusBadge(BuildContext context, String status, String time) {
    final colors = context.colors;
    Color bg = colors.yellowLight;
    Color text = colors.yellowDark;
    String label = time;

    if (status == 'ate') {
      bg = colors.greenLight;
      text = colors.greenDark;
      label = '✓ Khaya';
    } else if (status == 'skip') {
      bg = colors.redLight;
      text = colors.red;
      label = 'Skipped';
    } else if (status == 'leave') {
      bg = colors.orangeLight;
      text = colors.orange;
      label = '🏖️ Leave';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(
          context,
          color: text,
        ).copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final morningLabel = menu?.morningLabel.isNotEmpty == true
        ? menu!.morningLabel
        : 'Menu not set';
    final eveningLabel = menu?.eveningLabel.isNotEmpty == true
        ? menu!.eveningLabel
        : 'Menu not set';
    final morningTime = 'Morning';
    final eveningTime = menu?.eveningTime ?? 'Evening';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
        boxShadow: colors.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aaj ka Khana 🍽️',
                style: AppTextStyles.headingSmall(context, color: colors.text),
              ),
              if (onRateTap != null)
                GestureDetector(
                  onTap: onRateTap,
                  child: Text(
                    'Rate Meal',
                    style: AppTextStyles.caption(
                      context,
                      color: colors.yellowDark,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Morning row
          Row(
            children: [
              const Text('🌅', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Breakfast',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                    Text(
                      morningLabel,
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(
                context,
                attendance?.morningStatus ?? 'pending',
                morningTime,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(height: 1),
          ),
          // Evening row
          Row(
            children: [
              const Text('🌙', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dinner',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                    Text(
                      eveningLabel,
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(
                context,
                attendance?.eveningStatus ?? 'pending',
                eveningTime,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
