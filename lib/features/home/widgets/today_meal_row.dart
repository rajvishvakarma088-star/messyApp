import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/menu_model.dart';
import '../../../models/attendance_record_model.dart';

class TodayMealRow extends StatelessWidget {
  final MenuModel? menu;
  final AttendanceRecordModel? attendance;
  final VoidCallback? onRateTap;

  const TodayMealRow({super.key, this.menu, this.attendance, this.onRateTap});

  @override
  Widget build(BuildContext context) {
    const retroSurface = Color(0xFFFFFDF8);
    const retroGold = Color(0xFFD68B23);
    const retroCream = Color(0xFF2B2013);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: retroSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0x172B2013), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2B2013),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aaj ka thali',
                style: GoogleFonts.fraunces(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: retroCream,
                ),
              ),
              if (onRateTap != null)
                GestureDetector(
                  onTap: onRateTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Check menu',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: retroGold,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.chevron_right, size: 12, color: retroGold),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPlateIllustration(),
        ],
      ),
    );
  }

  Widget _buildPlateIllustration() {
    final morningStatus = attendance?.morningStatus ?? 'pending';
    final eveningStatus = attendance?.eveningStatus ?? 'pending';

    final isMorningAte = morningStatus == 'ate';
    final isEveningAte = eveningStatus == 'ate';

    final morningLabel = menu?.morningLabel.isNotEmpty == true
        ? menu!.morningLabel
        : 'Menu not set';
    final eveningLabel = menu?.eveningLabel.isNotEmpty == true
        ? menu!.eveningLabel
        : 'Menu not set';

    return Center(
      child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          children: [
            // Plate Base
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFFFEFBF3), Color(0xFFEDE0C4)],
                  center: Alignment(-0.32, -0.28),
                  radius: 0.72,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x142B2013),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
            // Inner Rim
            Center(
              child: Container(
                width: 192,
                height: 192,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0x1F2B2013),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            // Breakfast Katori
            Positioned(
              top: 26,
              left: 22,
              child: _buildKatori(
                label: morningLabel,
                isFilled: isMorningAte,
                icon: Icons.wb_sunny_outlined,
              ),
            ),
            // Dinner Katori
            Positioned(
              bottom: 24,
              right: 22,
              child: _buildKatori(
                label: eveningLabel,
                isFilled: isEveningAte,
                icon: Icons.nightlight_round_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKatori({
    required String label,
    required bool isFilled,
    required IconData icon,
  }) {
    if (isFilled) {
      return Container(
        width: 78,
        height: 78,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Color(0xFFD68B23), Color(0xFFB06F16)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x73D68B23),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF2A1B08)),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3A2609),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    } else {
      return Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF1E7D4),
          border: Border.all(
            color: const Color(0xFFAE9C81),
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF8A7A62)),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF8A7A62),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }
  }
}
