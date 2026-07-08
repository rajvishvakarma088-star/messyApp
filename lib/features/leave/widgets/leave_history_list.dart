import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/leave_model.dart';
import '../../../core/utils/date_utils.dart';

class LeaveHistoryList extends StatelessWidget {
  final List<LeaveModel> leaves;

  const LeaveHistoryList({super.key, required this.leaves});

  Widget _getStatusPill(BuildContext context, String status) {
    final colors = context.colors;
    Color bg = colors.yellowLight;
    Color text = colors.yellowDark;

    if (status == 'approved') {
      bg = colors.greenLight;
      text = colors.green;
    } else if (status == 'rejected') {
      bg = colors.redLight;
      text = colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.caption(
          context,
          color: text,
        ).copyWith(fontWeight: FontWeight.bold, fontSize: 9),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (leaves.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Column(
            children: [
              const Text('🏝️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                'No leave requests found.',
                style: AppTextStyles.bodyMedium(context, color: colors.text3),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: leaves.length,
      itemBuilder: (context, index) {
        final leave = leaves[index];
        final formattedFrom = AppDateUtils.formatDisplayDate(
          AppDateUtils.parseDbDate(leave.fromDate),
        );
        final formattedTo = AppDateUtils.formatDisplayDate(
          AppDateUtils.parseDbDate(leave.toDate),
        );

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          color: colors.card,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$formattedFrom  →  $formattedTo',
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                    _getStatusPill(context, leave.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Reason: ${leave.reason}',
                  style: AppTextStyles.bodyMedium(context, color: colors.text2),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Meals: ${leave.leaveType.toUpperCase()}  ·  Duration: ${leave.daysCount} Days',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                    Text(
                      'Applied: ${AppDateUtils.formatDisplayDate(leave.appliedAt)}',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
