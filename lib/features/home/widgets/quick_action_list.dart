import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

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

  void _showExtraMealRequest(BuildContext context) {
    final colors = context.colors;
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.bg,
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
                style: AppTextStyles.headingMedium(context, color: colors.text),
              ),
              const SizedBox(height: 6),
              Text(
                'Request additional plates for guests or extra hunger. Mess owner will receive this note.',
                style: AppTextStyles.caption(context, color: colors.text3),
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Details / Count',
                hintText: 'e.g., 1 extra plate for guest tonight',
                controller: controller,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Send Request',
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
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.yellowLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: colors.yellowDark, size: 18),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyLarge(context, color: colors.text),
              ),
            ),
            Icon(Icons.chevron_right, color: colors.text3, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
        boxShadow: colors.shadowSm,
      ),
      child: Column(
        children: [
          _buildRow(
            context,
            Icons.check_circle_outline,
            'Mark My Attendance',
            () => context.go('/member/attendance'),
          ),
          const Divider(height: 1, indent: 64),
          _buildRow(
            context,
            Icons.event_note,
            'Apply for Leave',
            () => context.go('/member/leave'),
          ),
          const Divider(height: 1, indent: 64),
          _buildRow(
            context,
            Icons.account_balance_wallet_outlined,
            'Pay Mess Bill',
            () => context.go('/member/bill'),
          ),
          const Divider(height: 1, indent: 64),
          _buildRow(
            context,
            Icons.star_outline,
            "Rate Today's Meal",
            () => context.go('/member/menu'),
          ),
          const Divider(height: 1, indent: 64),
          _buildRow(
            context,
            Icons.restaurant,
            'Request Extra Meal',
            () => _showExtraMealRequest(context),
          ),
        ],
      ),
    );
  }
}
