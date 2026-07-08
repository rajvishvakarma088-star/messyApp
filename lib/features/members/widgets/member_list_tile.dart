import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/member_model.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/constants/app_constants.dart';

class MemberListTile extends StatelessWidget {
  final MemberModel member;
  final VoidCallback onTap;

  const MemberListTile({super.key, required this.member, required this.onTap});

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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final planName = member.plan == 'half' ? 'Half Thali' : 'Full Thali';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: colors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: _getAvatarGradient(member.name),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            _getInitials(member.name),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                member.name,
                style: AppTextStyles.bodyLarge(context, color: colors.text),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: member.plan == 'half'
                    ? colors.yellowLight
                    : colors.orangeLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                planName,
                style: AppTextStyles.caption(
                  context,
                  color: member.plan == 'half'
                      ? colors.yellowDark
                      : colors.orange,
                ).copyWith(fontWeight: FontWeight.bold, fontSize: 9),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              member.phone,
              style: AppTextStyles.bodyMedium(context, color: colors.text2),
            ),
            const SizedBox(height: 2),
            Text(
              'Joined: ${AppDateUtils.formatDisplayDate(member.joinDate)}',
              style: AppTextStyles.caption(context, color: colors.text3),
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right, color: colors.text3),
      ),
    );
  }
}
