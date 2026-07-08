import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/leave_provider.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/notification_provider.dart';

class OwnerHomeScreen extends ConsumerWidget {
  const OwnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final userProfileAsync = ref.watch(userProfileProvider);
    final messAsync = ref.watch(currentMessProvider);
    final membersAsync = ref.watch(messMembersProvider);
    final pendingLeavesAsync = ref.watch(pendingLeavesProvider);
    final unreadNotifications = ref.watch(unreadNotificationsCountProvider);

    // Attendance counts
    final todayAttendance = ref.watch(todayAttendanceProvider).value ?? [];

    if (userProfileAsync.isLoading || messAsync.isLoading) {
      return Scaffold(
        backgroundColor: colors.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final user = userProfileAsync.value;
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

    // Calculations
    final membersList = membersAsync.value ?? [];
    final activeMembersCount = membersList
        .where((m) => m.isActive && m.role == 'member')
        .length;
    final pendingLeavesCount = pendingLeavesAsync.value?.length ?? 0;

    int morningAte = 0;
    int eveningAte = 0;
    for (var rec in todayAttendance) {
      if (rec.morningStatus == 'ate') morningAte++;
      if (rec.eveningStatus == 'ate') eveningAte++;
    }

    final List<Map<String, String>> activities = [
      {
        'title': 'Attendance overview',
        'time': 'Today',
        'desc':
            '$morningAte morning meals and $eveningAte evening meals are marked as ate.',
      },
      {
        'title': pendingLeavesCount > 0
            ? 'Leave review pending'
            : 'Leave queue clear',
        'time': 'Live',
        'desc': pendingLeavesCount > 0
            ? '$pendingLeavesCount leave request${pendingLeavesCount == 1 ? '' : 's'} waiting for approval.'
            : 'No pending leave approvals right now.',
      },
      {
        'title': 'Residents linked',
        'time': 'Live',
        'desc':
            '$activeMembersCount active resident${activeMembersCount == 1 ? '' : 's'} currently mapped to ${mess.name}.',
      },
    ];

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(currentMessProvider);
            ref.invalidate(messMembersProvider);
            ref.invalidate(pendingLeavesProvider);
            ref.invalidate(todayAttendanceProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── HEADER ───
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
                            'Owner Dashboard 🏪',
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
                            mess.name,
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
                          // Profile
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

                // ─── BLUE GRADIENT SUMMARY HERO CARD ───
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.blue, colors.purple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: colors.shadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Meal count 🍽️",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '🌅 Morning',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$morningAte / $activeMembersCount ate',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '🌙 Evening',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$eveningAte / $activeMembersCount ate',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ─── PENDING ACTIONS ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Pending Actions ⚠️',
                    style: AppTextStyles.headingSmall(
                      context,
                      color: colors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Leave Approvals',
                          value: '$pendingLeavesCount Requests',
                          icon: Icons.hourglass_empty,
                          textColor: pendingLeavesCount > 0
                              ? colors.orange
                              : null,
                          onTap: () => context.go('/owner/leaves'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Total Residents',
                          value: '$activeMembersCount Active',
                          icon: Icons.people_outline,
                          onTap: () => context.go('/owner/members'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ─── QUICK SHORTCUTS ───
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.6,
                        ),
                    children: [
                      _buildShortcutCard(
                        context,
                        Icons.check_circle_outline,
                        'Mark Daily Attendance',
                        () => context.go('/owner/attendance'),
                      ),
                      _buildShortcutCard(
                        context,
                        Icons.restaurant_menu,
                        'Manage Meal Menu',
                        () => context.go('/owner/menu'),
                      ),
                      _buildShortcutCard(
                        context,
                        Icons.payments_outlined,
                        'Generate & View Bills',
                        () => context.go('/owner/bills'),
                      ),
                      _buildShortcutCard(
                        context,
                        Icons.person_add_alt_1,
                        'Add New Resident',
                        () => context.go('/owner/add-member'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ─── RECENT ACTIVITY FEED ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Recent Activity 📝',
                    style: AppTextStyles.headingSmall(
                      context,
                      color: colors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.cardBorder),
                    boxShadow: colors.shadowSm,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activities.length,
                    separatorBuilder: (_, _) => const Divider(height: 24),
                    itemBuilder: (context, index) {
                      final act = activities[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: colors.yellow,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      act['title']!,
                                      style: AppTextStyles.bodyLarge(
                                        context,
                                        color: colors.text,
                                      ),
                                    ),
                                    Text(
                                      act['time']!,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: colors.text3,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  act['desc']!,
                                  style: AppTextStyles.bodyMedium(
                                    context,
                                    color: colors.text2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShortcutCard(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.cardBorder),
          boxShadow: colors.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: colors.yellowDark, size: 24),
            Text(
              label,
              style: AppTextStyles.bodyLarge(
                context,
                color: colors.text,
              ).copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
