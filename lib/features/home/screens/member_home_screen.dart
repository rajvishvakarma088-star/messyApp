import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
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

class MemberHomeScreen extends ConsumerWidget {
  const MemberHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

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
      return Scaffold(
        backgroundColor: colors.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final user = userProfileAsync.value;
    final member = currentMemberAsync.value;
    final mess = messAsync.value;

    if (user == null || mess == null) {
      return Scaffold(
        backgroundColor: colors.bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No Mess data found. Please link or re-login.'),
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
      backgroundColor: colors.bg,
      body: SafeArea(
        child: RefreshIndicator(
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
                    horizontal: 18.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Namaste 🙏',
                            style:
                                AppTextStyles.caption(
                                  context,
                                  color: colors.text3,
                                ).copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.6,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.name,
                            style: AppTextStyles.headingMedium(
                              context,
                              color: colors.text,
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
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: colors.cardBorder),
                              ),
                              child: Badge(
                                isLabelVisible: unreadNotifications > 0,
                                label: Text(
                                  unreadNotifications > 9
                                      ? '9+'
                                      : '$unreadNotifications',
                                ),
                                child: Icon(
                                  Icons.notifications_none,
                                  size: 18,
                                  color: colors.text2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Profile / Theme Toggle
                          GestureDetector(
                            onTap: () => context.push('/profile'),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: colors.cardBorder),
                              ),
                              child: Icon(
                                Icons.person_outline,
                                size: 18,
                                color: colors.text2,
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
                  error: (_, __) => TodayMealRow(attendance: myAttendance),
                ),

                const SizedBox(height: 20),

                // ─── MONTHLY STATS ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'This Month Stats 📊',
                    style: AppTextStyles.headingSmall(
                      context,
                      color: colors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: QuickStatsGrid(
                    mealsAttended: mealsAttended.toString(),
                    leavesTaken: approvedLeavesCount.toString(),
                    billAmount: billAmount,
                    avgRating: '—',
                  ),
                ),
                const SizedBox(height: 24),

                // ─── QUICK ACTIONS ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Quick Actions ⚡',
                    style: AppTextStyles.headingSmall(
                      context,
                      color: colors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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
}
