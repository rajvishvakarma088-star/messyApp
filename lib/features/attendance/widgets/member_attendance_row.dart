import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/member_model.dart';
import '../../../models/attendance_record_model.dart';
import '../../../core/constants/app_constants.dart';

class MemberAttendanceRow extends StatelessWidget {
  final MemberModel member;
  final AttendanceRecordModel? record;
  final double planPrice;
  final Function(String meal, String newStatus) onToggle;

  const MemberAttendanceRow({
    super.key,
    required this.member,
    required this.record,
    required this.planPrice,
    required this.onToggle,
  });

  // Generates deterministic gradient and initials
  LinearGradient _getAvatarGradient(String name) {
    final code = name.hashCode.abs() % AppConstants.avatarGradients.length;
    final pair = AppConstants.avatarGradients[code];
    return LinearGradient(
      colors: [Color(pair[0].toInt()), Color(pair[1].toInt())],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildMealToggler(
    BuildContext context, {
    required String label,
    required String status,
    required Function(String status) onChange,
  }) {
    final colors = context.colors;

    if (status == 'leave') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: colors.orangeLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.orange.withValues(alpha: 0.3)),
        ),
        child: Text(
          '🏖️ Leave',
          style: AppTextStyles.caption(
            context,
            color: colors.orange,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      );
    }

    final isAte = status == 'ate';
    final isSkip = status == 'skip';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.caption(
            context,
            color: colors.text2,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        // Ate Button
        GestureDetector(
          onTap: () => onChange(isAte ? 'pending' : 'ate'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isAte ? colors.green : colors.card,
              shape: BoxShape.circle,
              border: Border.all(
                color: isAte ? colors.green : colors.cardBorder,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.check,
              size: 16,
              color: isAte ? Colors.white : colors.text3,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Skip Button
        GestureDetector(
          onTap: () => onChange(isSkip ? 'pending' : 'skip'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isSkip ? colors.red : colors.card,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSkip ? colors.red : colors.cardBorder,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.close,
              size: 16,
              color: isSkip ? Colors.white : colors.text3,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final planName = member.plan == 'half' ? 'Half' : 'Full';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
        boxShadow: colors.shadowSm,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: _getAvatarGradient(member.name),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(member.name),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$planName Thali · ₹${planPrice.toStringAsFixed(0)}/mo',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMealToggler(
                context,
                label: '🌅 Morning',
                status: record?.morningStatus ?? 'pending',
                onChange: (status) => onToggle('morning', status),
              ),
              _buildMealToggler(
                context,
                label: '🌙 Evening',
                status: record?.eveningStatus ?? 'pending',
                onChange: (status) => onToggle('evening', status),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
