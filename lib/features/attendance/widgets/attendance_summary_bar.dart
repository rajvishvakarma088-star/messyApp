import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/member_provider.dart';

class AttendanceSummaryBar extends ConsumerWidget {
  const AttendanceSummaryBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final attendance = ref.watch(todayAttendanceProvider).value ?? [];
    final members = ref.watch(messMembersProvider).value ?? [];
    final activeMembersCount = members
        .where((m) => m.isActive && m.role == 'member')
        .length;
    final mess = ref.watch(currentMessProvider).value;

    int morningAte = 0;
    int eveningAte = 0;

    for (var rec in attendance) {
      if (rec.morningStatus == 'ate') morningAte++;
      if (rec.eveningStatus == 'ate') eveningAte++;
    }

    final double rateM = mess?.morningMealRate ?? 0;
    final double rateE = mess?.eveningMealRate ?? 0;
    final double totalRevenue = (morningAte * rateM) + (eveningAte * rateE);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.yellowLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.yellow.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '🌅 M: $morningAte/$activeMembersCount ate  ·  🌙 E: $eveningAte/$activeMembersCount ate',
              style: AppTextStyles.caption(
                context,
                color: colors.yellowDark,
              ).copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '₹${totalRevenue.toStringAsFixed(0)} today',
            style: AppTextStyles.caption(
              context,
              color: colors.yellowDark,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
