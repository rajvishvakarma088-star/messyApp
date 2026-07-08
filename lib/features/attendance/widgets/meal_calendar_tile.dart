import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/attendance_record_model.dart';

class MealCalendarTile extends StatelessWidget {
  final DateTime date;
  final AttendanceRecordModel? record;
  final VoidCallback onTap;

  const MealCalendarTile({
    super.key,
    required this.date,
    required this.record,
    required this.onTap,
  });

  Color _getCellColor(BuildContext context) {
    final colors = context.colors;
    final today = DateTime.now();

    // Check if future date
    if (date.isAfter(DateTime(today.year, today.month, today.day))) {
      return colors.text3.withValues(alpha: 0.12);
    }

    if (record == null) {
      return colors.text3.withValues(alpha: 0.12);
    }

    final morning = record!.morningStatus;
    final evening = record!.eveningStatus;

    if (morning == 'leave' || evening == 'leave') {
      return colors.orange.withValues(alpha: 0.8);
    }

    if (morning == 'ate' && evening == 'ate') {
      return colors.green.withValues(alpha: 0.8);
    }

    if (morning == 'skip' && evening == 'skip') {
      return colors.red.withValues(alpha: 0.8);
    }

    if (morning == 'ate' || evening == 'ate') {
      return colors.yellow.withValues(alpha: 0.8);
    }

    return colors.text3.withValues(alpha: 0.2); // Pending/Unmarked
  }

  Color _getTextColor(BuildContext context, Color cellColor) {
    final colors = context.colors;
    final today = DateTime.now();

    if (date.isAfter(DateTime(today.year, today.month, today.day))) {
      return colors.text3;
    }
    // High contrast for white text on colored backgrounds
    if (cellColor == colors.text3.withValues(alpha: 0.12)) {
      return colors.text;
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cellColor = _getCellColor(context);
    final textColor = _getTextColor(context, cellColor);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                date.day == DateTime.now().day &&
                    date.month == DateTime.now().month &&
                    date.year == DateTime.now().year
                ? colors.yellowDark
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '${date.day}',
          style: AppTextStyles.bodyLarge(
            context,
            color: textColor,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
