import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/utils/date_utils.dart';
import '../providers/mess_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/attendance_record_model.dart';
import '../features/attendance/screens/attendance_scanner_screen.dart';
import '../providers/auth_provider.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/create_mess_screen.dart';
import '../features/auth/screens/join_mess_screen.dart';

import '../features/home/screens/member_home_screen.dart';
import '../features/home/screens/owner_home_screen.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/attendance/screens/my_attendance_screen.dart';
import '../features/menu/screens/menu_screen.dart';
import '../features/menu/screens/manage_menu_screen.dart';
import '../features/bill/screens/bill_screen.dart';
import '../features/bill/screens/all_bills_screen.dart';
import '../features/leave/screens/leave_screen.dart';
import '../features/leave/screens/manage_leaves_screen.dart';
import '../features/members/screens/members_screen.dart';
import '../features/members/screens/add_member_screen.dart';
import '../features/members/screens/member_detail_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';

import '../core/theme/app_theme.dart';

// Shell scaffolding widgets for persistent bottom navigation
class MemberShell extends ConsumerWidget {
  final Widget child;
  const MemberShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPath = GoRouterState.of(context).uri.path;

    int getIndex() {
      if (currentPath.contains('/member/attendance')) return 1;
      if (currentPath.contains('/member/bill')) return 3;
      if (currentPath.contains('/member/leave')) return 4;
      return 0;
    }

    void navigate(int index) {
      if (index == 2) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const MemberQrBottomSheet(),
        );
        return;
      }
      switch (index) {
        case 0:
          context.go('/member/home');
          break;
        case 1:
          context.go('/member/attendance');
          break;
        case 3:
          context.go('/member/bill');
          break;
        case 4:
          context.go('/member/leave');
          break;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: _ShellNavigationBar(
        selectedIndex: getIndex(),
        onDestinationSelected: navigate,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Bill',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Leave',
          ),
        ],
      ),
    );
  }
}

class OwnerShell extends ConsumerWidget {
  final Widget child;
  const OwnerShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPath = GoRouterState.of(context).uri.path;

    int getIndex() {
      if (currentPath.contains('/owner/attendance')) return 1;
      if (currentPath.contains('/owner/members')) return 3;
      if (currentPath.contains('/owner/bills')) return 4;
      return 0;
    }

    void navigate(int index) {
      if (index == 2) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const OwnerQrBottomSheet(),
        );
        return;
      }
      switch (index) {
        case 0:
          context.go('/owner/home');
          break;
        case 1:
          context.go('/owner/attendance');
          break;
        case 3:
          context.go('/owner/members');
          break;
        case 4:
          context.go('/owner/bills');
          break;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: _ShellNavigationBar(
        selectedIndex: getIndex(),
        onDestinationSelected: navigate,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.rule),
            selectedIcon: Icon(Icons.rule_folder),
            label: 'Mark',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code),
            selectedIcon: Icon(Icons.qr_code),
            label: 'QR Code',
          ),
          NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group),
            label: 'Members',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Bills',
          ),
        ],
      ),
    );
  }
}

class _ShellNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  const _ShellNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(top: BorderSide(color: colors.cardBorder)),
        boxShadow: colors.shadowSm,
      ),
      child: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 66,
            backgroundColor: colors.card,
            indicatorColor: colors.yellowLight,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? colors.yellowDark : colors.text3,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                color: selected ? colors.yellowDark : colors.text3,
                size: 22,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: destinations,
          ),
        ),
      ),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final userProfileAsync = ref.watch(userProfileProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final path = state.uri.path;

      if (authState.isLoading) return null;

      if (!isLoggedIn) {
        if (path == '/' ||
            path == '/onboarding' ||
            path == '/login' ||
            path == '/register') {
          return null;
        }
        return '/login';
      }

      // If user is logged in
      final userProfile = userProfileAsync.value;
      if (userProfileAsync.isLoading) return null;

      if (userProfile == null) {
        // User created account but profile doesn't exist in Firestore
        if (path == '/register' || path == '/login') return null;
        return '/register';
      }

      if (userProfile.messId.isEmpty) {
        if (path == '/create-mess' ||
            path == '/join-mess' ||
            path == '/register') {
          return null;
        }
        return userProfile.role == 'owner' ? '/create-mess' : '/join-mess';
      }

      // Root path redirects to role main screens
      if (path == '/' ||
          path == '/login' ||
          path == '/register' ||
          path == '/onboarding') {
        return userProfile.role == 'owner' ? '/owner/home' : '/member/home';
      }

      // Guards
      if (userProfile.role == 'member' && path.startsWith('/owner')) {
        return '/member/home';
      }
      if (userProfile.role == 'owner' && path.startsWith('/member')) {
        return '/owner/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/create-mess',
        builder: (context, state) => const CreateMessScreen(),
      ),
      GoRoute(
        path: '/join-mess',
        builder: (context, state) => const JoinMessScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) => const EditProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Member Shell Routes
      ShellRoute(
        builder: (context, state, child) => MemberShell(child: child),
        routes: [
          GoRoute(
            path: '/member/home',
            builder: (context, state) => const MemberHomeScreen(),
          ),
          GoRoute(
            path: '/member/attendance',
            builder: (context, state) => const MyAttendanceScreen(),
          ),
          GoRoute(
            path: '/member/menu',
            builder: (context, state) => const MenuScreen(),
          ),
          GoRoute(
            path: '/member/bill',
            builder: (context, state) => const BillScreen(),
          ),
          GoRoute(
            path: '/member/leave',
            builder: (context, state) => const LeaveScreen(),
          ),
        ],
      ),

      // Owner Shell Routes
      ShellRoute(
        builder: (context, state, child) => OwnerShell(child: child),
        routes: [
          GoRoute(
            path: '/owner/home',
            builder: (context, state) => const OwnerHomeScreen(),
          ),
          GoRoute(
            path: '/owner/attendance',
            builder: (context, state) => const AttendanceScreen(),
          ),
          GoRoute(
            path: '/owner/menu',
            builder: (context, state) => const ManageMenuScreen(),
          ),
          GoRoute(
            path: '/owner/members',
            builder: (context, state) => const MembersScreen(),
          ),
          GoRoute(
            path: '/owner/bills',
            builder: (context, state) => const AllBillsScreen(),
          ),
          GoRoute(
            path: '/owner/leaves',
            builder: (context, state) => const ManageLeavesScreen(),
          ),
          GoRoute(
            path: '/owner/add-member',
            builder: (context, state) => const AddMemberScreen(),
          ),
          GoRoute(
            path: '/owner/member/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return MemberDetailScreen(memberId: id);
            },
          ),
        ],
      ),
    ],
  );
});

class MemberQrBottomSheet extends ConsumerWidget {
  const MemberQrBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(userProfileProvider);
    final currentMemberAsync = ref.watch(currentMemberProvider);
    final attendanceRecords = ref.watch(todayAttendanceProvider).value ?? [];
    final messAsync = ref.watch(currentMessProvider);

    const retroBg = Color(0xFFF8F2E5);
    const retroSurface = Color(0xFFFFFDF8);
    const retroSurface2 = Color(0xFFF1E7D4);
    const retroGold = Color(0xFFD68B23);
    const retroChili = Color(0xFFC2492F);
    const retroLeaf = Color(0xFF5C7A3E);
    const retroCream = Color(0xFF2B2013);
    const retroMuted = Color(0xFF8A7A62);
    const retroFaint = Color(0xFFAE9C81);

    if (userProfileAsync.isLoading ||
        currentMemberAsync.isLoading ||
        messAsync.isLoading) {
      return Container(
        height: 300,
        decoration: const BoxDecoration(
          color: retroBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: const Center(child: CircularProgressIndicator(color: retroGold)),
      );
    }

    final user = userProfileAsync.value;
    final member = currentMemberAsync.value;
    final mess = messAsync.value;

    if (user == null || mess == null) {
      return Container(
        height: 300,
        decoration: const BoxDecoration(
          color: retroBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Text(
          'No active mess data found.',
          style: GoogleFonts.plusJakartaSans(color: retroCream),
        ),
      );
    }

    final memberId = member?.id ?? user.uid;
    final memberName = member?.name ?? user.name;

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

    return Container(
      decoration: const BoxDecoration(
        color: retroBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0x262B2013),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: retroSurface,
              borderRadius: BorderRadius.circular(24),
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildAttendanceStatusPill(
                        '🌅 Morning Meal',
                        myAttendance.morningStatus,
                        retroLeaf,
                        retroChili,
                        retroGold,
                        retroMuted,
                        retroFaint,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildAttendanceStatusPill(
                        '🌙 Evening Meal',
                        myAttendance.eveningStatus,
                        retroLeaf,
                        retroChili,
                        retroGold,
                        retroMuted,
                        retroFaint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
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
                      Navigator.pop(context);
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
        ],
      ),
    );
  }

  Widget _buildAttendanceStatusPill(
    String mealName,
    String status,
    Color leaf,
    Color chili,
    Color gold,
    Color muted,
    Color faint,
  ) {
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (status) {
      case 'ate':
        statusColor = leaf;
        statusIcon = Icons.check_circle_outline;
        statusLabel = 'Ate';
        break;
      case 'skip':
        statusColor = chili;
        statusIcon = Icons.cancel_outlined;
        statusLabel = 'Skipped';
        break;
      case 'leave':
        statusColor = gold;
        statusIcon = Icons.time_to_leave;
        statusLabel = 'On Leave';
        break;
      default:
        statusColor = muted;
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
                    color: faint,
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

class OwnerQrBottomSheet extends ConsumerStatefulWidget {
  const OwnerQrBottomSheet({super.key});

  @override
  ConsumerState<OwnerQrBottomSheet> createState() => _OwnerQrBottomSheetState();
}

class _OwnerQrBottomSheetState extends ConsumerState<OwnerQrBottomSheet> {
  String? _selectedMeal;

  @override
  void initState() {
    super.initState();
    final hour = DateTime.now().hour;
    _selectedMeal = hour < 16 ? 'morning' : 'evening';
  }

  @override
  Widget build(BuildContext context) {
    final messAsync = ref.watch(currentMessProvider);

    const retroBg = Color(0xFFF8F2E5);
    const retroSurface = Color(0xFFFFFDF8);
    const retroSurface2 = Color(0xFFF1E7D4);
    const retroGold = Color(0xFFD68B23);
    const retroCream = Color(0xFF2B2013);
    const retroMuted = Color(0xFF8A7A62);

    if (messAsync.isLoading) {
      return Container(
        height: 350,
        decoration: const BoxDecoration(
          color: retroBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: const Center(child: CircularProgressIndicator(color: retroGold)),
      );
    }

    final mess = messAsync.value;
    if (mess == null) {
      return Container(
        height: 350,
        decoration: const BoxDecoration(
          color: retroBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Text(
          'No active mess data found.',
          style: GoogleFonts.plusJakartaSans(color: retroCream),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: retroBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0x262B2013),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: retroSurface,
              borderRadius: BorderRadius.circular(24),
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: retroSurface2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.qr_code,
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
                            'Today\'s Attendance QR 📱',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: retroCream,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Select a meal below. Residents can scan this code to check in.',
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('🌅 Morning'),
                      selected: _selectedMeal == 'morning',
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedMeal = 'morning');
                        }
                      },
                      selectedColor: retroSurface2,
                      checkmarkColor: retroGold,
                      labelStyle: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: _selectedMeal == 'morning'
                            ? retroGold
                            : retroMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ChoiceChip(
                      label: const Text('🌙 Evening'),
                      selected: _selectedMeal == 'evening',
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedMeal = 'evening');
                        }
                      },
                      selectedColor: retroSurface2,
                      checkmarkColor: retroGold,
                      labelStyle: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: _selectedMeal == 'evening'
                            ? retroGold
                            : retroMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0x172B2013),
                      width: 1.5,
                    ),
                  ),
                  child: QrImageView(
                    data: 'mess_attendance_qr:${mess.id}:${AppDateUtils.formatDateForDb(DateTime.now())}:$_selectedMeal',
                    version: QrVersions.auto,
                    size: 180.0,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Colors.black,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Showing QR for: ${_selectedMeal == 'morning' ? '🌅 Morning Meal' : '🌙 Evening Meal'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: retroGold,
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
