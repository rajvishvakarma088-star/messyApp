import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/loading_shimmer.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/menu_provider.dart';
import '../../../providers/leave_provider.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/bill_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../models/attendance_record_model.dart';
import '../widgets/hero_mess_card.dart';
import '../widgets/today_meal_row.dart';
import '../widgets/quick_stats_grid.dart';
import '../widgets/quick_action_list.dart';
import '../../attendance/screens/attendance_scanner_screen.dart';

class MemberHomeScreen extends ConsumerWidget {
  const MemberHomeScreen({super.key});

  // Retro design tokens
  static const retroBg = Color(0xFFF8F2E5);
  static const retroSurface = Color(0xFFFFFDF8);
  static const retroSurface2 = Color(0xFFF1E7D4);
  static const retroGold = Color(0xFFD68B23);
  static const retroChili = Color(0xFFC2492F);
  static const retroLeaf = Color(0xFF5C7A3E);
  static const retroCream = Color(0xFF2B2013);
  static const retroMuted = Color(0xFF8A7A62);
  static const retroFaint = Color(0xFFAE9C81);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Auth & Profile
    final userProfileAsync = ref.watch(userProfileProvider);
    final currentMemberAsync = ref.watch(currentMemberProvider);

    // Mess details
    final messAsync = ref.watch(currentMessProvider);

    // Daily meal menu & attendance
    final menuAsync = ref.watch(todayMenuProvider);
    final attendanceRecords = ref.watch(todayAttendanceProvider).value ?? [];
    final unreadNotifications = ref.watch(unreadNotificationsCountProvider);

    if (userProfileAsync.isLoading ||
        currentMemberAsync.isLoading ||
        messAsync.isLoading) {
      return const Scaffold(
        backgroundColor: retroBg,
        body: Center(child: CircularProgressIndicator(color: retroGold)),
      );
    }

    final user = userProfileAsync.value;
    final member = currentMemberAsync.value;
    final mess = messAsync.value;

    if (user == null || mess == null) {
      return Scaffold(
        backgroundColor: retroBg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'No Mess data found. Please link or re-login.',
                style: GoogleFonts.plusJakartaSans(color: retroCream),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'Sign Out',
                onPressed: () async {
                  await ref.read(authServiceProvider).signOut();
                  ref.invalidate(userProfileProvider);
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
        ),
      );
    }

    final memberId = member?.id ?? user.uid;
    final memberName = member?.name ?? user.name;

    // Find current member's today's attendance record
    final myAttendance = attendanceRecords.firstWhere(
      (rec) => rec.memberId == memberId,
      orElse: () => AttendanceRecordModel(
        memberId: memberId,
        memberName: memberName,
        morningStatus: 'pending',
        eveningStatus: 'pending',
        markedBy: '',
      ),
    );

    // Dynamic stats
    final leaves = ref.watch(myLeavesProvider).value ?? [];
    final approvedLeavesCount = leaves
        .where((l) => l.status == 'approved')
        .length;

    // Calculate month metrics
    final selectedMonth = ref.watch(selectedBillMonthProvider);
    final monthAttendanceAsync = ref.watch(
      memberMonthAttendanceProvider(selectedMonth),
    );

    int mealsAttended = 0;
    monthAttendanceAsync.whenData((map) {
      for (var rec in map.values) {
        if (rec.morningStatus == 'ate') mealsAttended++;
        if (rec.eveningStatus == 'ate') mealsAttended++;
      }
    });

    final liveBillAsync = ref.watch(liveMonthlyBillProvider);
    final billAmount =
        liveBillAsync.value?.totalAmount.toStringAsFixed(0) ?? '0';

    return Scaffold(
      backgroundColor: retroBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: retroGold,
          onRefresh: () async {
            ref.invalidate(todayMenuProvider);
            ref.invalidate(todayAttendanceProvider);
            ref.invalidate(myLeavesProvider);
            ref.invalidate(liveMonthlyBillProvider);
            ref.invalidate(memberMonthAttendanceProvider(selectedMonth));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── CUSTOM HEADER ───
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22.0,
                    vertical: 18.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '🙏 Namaste',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: retroGold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.name,
                            style: GoogleFonts.fraunces(
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                              color: retroCream,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Notifications icon button
                          GestureDetector(
                            onTap: () => context.push('/notifications'),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: retroSurface,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0x172B2013), width: 1.2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0F2B2013),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Icon(
                                    Icons.notifications_none_outlined,
                                    size: 18,
                                    color: retroMuted,
                                  ),
                                  if (unreadNotifications > 0)
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: retroChili,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Profile
                          GestureDetector(
                            onTap: () => context.push('/profile'),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: retroSurface,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0x172B2013), width: 1.2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0F2B2013),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.person_outline_outlined,
                                size: 18,
                                color: retroMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ─── HERO CARD ───
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: HeroMessCard(mess: mess, member: member),
                ),
                const SizedBox(height: 12),

                // ─── MEALS STATUS ───
                menuAsync.when(
                  data: (menu) => TodayMealRow(
                    menu: menu,
                    attendance: myAttendance,
                    onRateTap: () => context.go('/member/menu'),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: LoadingShimmer(width: double.infinity, height: 130),
                  ),
                  error: (_, _) => TodayMealRow(attendance: myAttendance),
                ),

                const SizedBox(height: 20),

                // ─── QR CODE ATTENDANCE SCANNER CARD ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: retroSurface,
                      borderRadius: BorderRadius.circular(20),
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: retroSurface2,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner,
                                color: retroGold,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'QR Attendance Check-In 📲',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: retroCream,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Scan the owner\'s QR code to check in for today\'s meals.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: retroMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Quick status rows for meals
                        Row(
                          children: [
                            Expanded(
                              child: _buildAttendanceStatusPill(
                                context,
                                '🌅 Morning Meal',
                                myAttendance.morningStatus,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildAttendanceStatusPill(
                                context,
                                '🌙 Evening Meal',
                                myAttendance.eveningStatus,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: retroGold,
                              foregroundColor: const Color(0xFF2A1B08),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.camera_alt_outlined, size: 20),
                            label: Text(
                              'Open QR Scanner',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AttendanceScannerScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // ─── MONTHLY STATS ───
                Padding(
                  padding: const EdgeInsets.only(left: 22.0, top: 30.0, bottom: 14.0),
                  child: Text(
                    'This month',
                    style: GoogleFonts.fraunces(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: retroCream,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: QuickStatsGrid(
                    mealsAttended: mealsAttended.toString(),
                    leavesTaken: approvedLeavesCount.toString(),
                    billAmount: billAmount,
                    avgRating: '—',
                  ),
                ),

                // ─── QUICK ACTIONS ───
                Padding(
                  padding: const EdgeInsets.only(left: 22.0, top: 30.0, bottom: 14.0),
                  child: Text(
                    'Quick actions',
                    style: GoogleFonts.fraunces(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: retroCream,
                    ),
                  ),
                ),
                QuickActionList(
                  messId: mess.id,
                  memberId: memberId,
                  memberName: memberName,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceStatusPill(BuildContext context, String mealName, String status) {
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (status) {
      case 'ate':
        statusColor = retroLeaf;
        statusIcon = Icons.check_circle_outline;
        statusLabel = 'Ate';
        break;
      case 'skip':
        statusColor = retroChili;
        statusIcon = Icons.cancel_outlined;
        statusLabel = 'Skipped';
        break;
      case 'leave':
        statusColor = retroGold;
        statusIcon = Icons.time_to_leave;
        statusLabel = 'On Leave';
        break;
      default:
        statusColor = retroMuted;
        statusIcon = Icons.pending_outlined;
        statusLabel = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, color: statusColor, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mealName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: retroFaint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  statusLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
