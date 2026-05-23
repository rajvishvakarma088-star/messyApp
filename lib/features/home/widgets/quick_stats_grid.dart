import 'package:flutter/material.dart';
import '../../../core/widgets/stat_card.dart';

class QuickStatsGrid extends StatelessWidget {
  final String mealsAttended;
  final String leavesTaken;
  final String billAmount;
  final String avgRating;

  const QuickStatsGrid({
    super.key,
    required this.mealsAttended,
    required this.leavesTaken,
    required this.billAmount,
    required this.avgRating,
  });

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      children: [
        StatCard(
          title: 'Meals Attended',
          value: mealsAttended,
          icon: Icons.check_circle_outline,
        ),
        StatCard(
          title: 'Leaves Taken',
          value: leavesTaken,
          icon: Icons.event_available,
        ),
        StatCard(
          title: 'This Month Bill',
          value: '₹$billAmount',
          icon: Icons.receipt_long,
        ),
        StatCard(
          title: 'Meal Rating',
          value: '$avgRating ★',
          icon: Icons.star_border,
        ),
      ],
    );
  }
}
