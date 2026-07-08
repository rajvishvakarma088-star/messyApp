import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class QuickActionList extends StatelessWidget {
  final String messId;
  final String memberId;
  final String memberName;

  const QuickActionList({
    super.key,
    required this.messId,
    required this.memberId,
    required this.memberName,
  });

  // Retro design tokens
  static const retroBg = Color(0xFFF8F2E5);
  static const retroSurface = Color(0xFFFFFDF8);
  static const retroSurface2 = Color(0xFFF1E7D4);
  static const retroGold = Color(0xFFD68B23);
  static const retroCream = Color(0xFF2B2013);
  static const retroMuted = Color(0xFF8A7A62);
  static const retroFaint = Color(0xFFAE9C81);

  void _showExtraMealRequest(BuildContext context) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: retroBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Request Extra Meal 🍲',
                style: GoogleFonts.fraunces(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: retroCream,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Request additional plates for guests or extra hunger. Mess owner will receive this note.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: retroMuted,
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Details / Count',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: retroMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    style: GoogleFonts.plusJakartaSans(color: retroCream),
                    decoration: InputDecoration(
                      hintText: 'e.g., 1 extra plate for guest tonight',
                      hintStyle: GoogleFonts.plusJakartaSans(color: retroFaint),
                      filled: true,
                      fillColor: retroSurface,
                      contentPadding: const EdgeInsets.all(16),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0x172B2013)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: retroGold, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final details = controller.text.trim();
                    if (details.isEmpty) return;

                    try {
                      await FirebaseFirestore.instance
                          .collection('messes')
                          .doc(messId)
                          .collection('extra_requests')
                          .add({
                            'memberId': memberId,
                            'memberName': memberName,
                            'details': details,
                            'status': 'pending',
                            'timestamp': FieldValue.serverTimestamp(),
                          });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Request sent successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: retroGold,
                    foregroundColor: const Color(0xFF2A1B08),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Send Request',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: retroGold.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: retroGold, size: 17),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: retroCream,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: retroFaint,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: retroSurface,
        borderRadius: BorderRadius.circular(22),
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
        children: [
          _buildRow(
            context,
            Icons.check_circle_outline,
            'Mark my attendance',
            () => context.go('/member/attendance'),
          ),
          const Divider(height: 1, color: Color(0x172B2013)),
          _buildRow(
            context,
            Icons.event_note,
            'Apply for leave',
            () => context.go('/member/leave'),
          ),
          const Divider(height: 1, color: Color(0x172B2013)),
          _buildRow(
            context,
            Icons.account_balance_wallet_outlined,
            'Pay mess bill',
            () => context.go('/member/bill'),
          ),
          const Divider(height: 1, color: Color(0x172B2013)),
          _buildRow(
            context,
            Icons.star_outline,
            "Rate today's meal",
            () => context.go('/member/menu'),
          ),
          const Divider(height: 1, color: Color(0x172B2013)),
          _buildRow(
            context,
            Icons.restaurant,
            'Request extra meal',
            () => _showExtraMealRequest(context),
          ),
        ],
      ),
    );
  }
}
