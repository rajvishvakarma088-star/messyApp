import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

  Widget _buildStatCard({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    bool isCurrency = false,
    bool isRating = false,
  }) {
    // Retro design tokens
    const retroSurface = Color(0xFFFFFDF8);
    const retroGold = Color(0xFFD68B23);
    const retroCream = Color(0xFF2B2013);
    const retroMuted = Color(0xFF8A7A62);
    const retroFaint = Color(0xFFAE9C81);

    return Container(
      decoration: BoxDecoration(
        color: retroSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x172B2013), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C2B2013),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: retroMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 16, color: retroFaint),
            ],
          ),
          const SizedBox(height: 12),
          if (isCurrency)
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: retroGold,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.fraunces(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: retroCream,
                  ),
                ),
              ],
            )
          else if (isRating)
            Row(
              children: [
                Text(
                  value,
                  style: GoogleFonts.fraunces(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: retroCream,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.star, color: retroGold, size: 20),
              ],
            )
          else
            Text(
              value,
              style: GoogleFonts.fraunces(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: retroCream,
              ),
            ),
        ],
      ),
    );
  }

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
        _buildStatCard(
          context: context,
          label: 'Meals attended',
          value: mealsAttended,
          icon: Icons.check_circle_outline,
        ),
        _buildStatCard(
          context: context,
          label: 'Leaves taken',
          value: leavesTaken,
          icon: Icons.event_available,
        ),
        _buildStatCard(
          context: context,
          label: "This month's bill",
          value: billAmount,
          icon: Icons.receipt_long_outlined,
          isCurrency: true,
        ),
        _buildStatCard(
          context: context,
          label: 'Meal rating',
          value: avgRating,
          icon: Icons.star_border,
          isRating: true,
        ),
      ],
    );
  }
}
