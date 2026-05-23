import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stat_card.dart';

class LeaveBalanceRow extends StatelessWidget {
  final int totalAllowed;
  final int used;

  const LeaveBalanceRow({
    super.key,
    required this.totalAllowed,
    required this.used,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remaining = (totalAllowed - used).clamp(0, totalAllowed);

    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Allowed Leaves',
            value: '$totalAllowed Days',
            icon: Icons.event,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'Used',
            value: '$used Days',
            icon: Icons.check_circle_outline,
            textColor: colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'Remaining',
            value: '$remaining Days',
            icon: Icons.hourglass_empty,
            textColor: colors.green,
          ),
        ),
      ],
    );
  }
}
