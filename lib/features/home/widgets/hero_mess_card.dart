import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/mess_model.dart';
import '../../../models/member_model.dart';

class HeroMessCard extends StatelessWidget {
  final MessModel mess;
  final MemberModel? member;

  const HeroMessCard({super.key, required this.mess, this.member});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final daysLeft = lastDayOfMonth.difference(now).inDays + 1;

    final planName = member?.plan == 'half' ? 'Half Thali' : 'Full Thali';
    final planPrice = member?.plan == 'half'
        ? mess.monthlyPlanHalf
        : mess.monthlyPlanFull;

    // Retro design tokens
    const retroSurface = Color(0xFFFFFDF8);
    const retroSurface3 = Color(0xFFE8DAC0);
    const retroCream = Color(0xFF2B2013);
    const retroMuted = Color(0xFF8A7A62);
    const retroFaint = Color(0xFFAE9C81);
    const retroLeaf = Color(0xFF5C7A3E);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [retroSurface3, retroSurface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0x262B2013), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x122B2013),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mess.name,
                      style: GoogleFonts.fraunces(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: retroCream,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      mess.address,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: retroMuted,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: retroLeaf.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: retroLeaf.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: retroLeaf,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x405C7A3E),
                            blurRadius: 3,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Active',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: retroLeaf,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PLAN CHOSEN',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: retroFaint,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        planName,
                        style: GoogleFonts.fraunces(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: retroCream,
                        ),
                      ),
                      Text(
                        ' · ₹${planPrice.toStringAsFixed(0)}/mo',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: retroMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'DAYS LEFT',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: retroFaint,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$daysLeft',
                        style: GoogleFonts.fraunces(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: retroCream,
                        ),
                      ),
                      Text(
                        ' days',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: retroMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
