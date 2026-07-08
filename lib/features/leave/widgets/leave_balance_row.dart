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
    final totalText = '$totalAllowed Day${totalAllowed == 1 ? '' : 's'}';
    final usedText = '$used Day${used == 1 ? '' : 's'}';
    final remainingText = '$remaining Day${remaining == 1 ? '' : 's'}';

    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Allowed Leaves',
            value: totalText,
            icon: Icons.event,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'Used / Pending',
            value: usedText,
            icon: Icons.check_circle_outline,
            textColor: colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'Remaining',
            value: remainingText,
            icon: Icons.hourglass_empty,
            textColor: colors.green,
          ),
        ),
      ],
    );
  }
}
