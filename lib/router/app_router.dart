import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import 'package:google_fonts/google_fonts.dart';

// Shell scaffolding widgets for persistent bottom navigation
class MemberShell extends StatelessWidget {
  final Widget child;
  const MemberShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final currentPath = GoRouterState.of(context).uri.path;
    
    int getIndex() {
      if (currentPath.contains('/member/attendance')) return 1;
      if (currentPath.contains('/member/menu')) return 2;
      if (currentPath.contains('/member/bill')) return 3;
      if (currentPath.contains('/member/leave')) return 4;
      return 0;
    }

    void navigate(int index) {
      switch (index) {
        case 0:
          context.go('/member/home');
          break;
        case 1:
          context.go('/member/attendance');
          break;
        case 2:
          context.go('/member/menu');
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
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: colors.card,
          border: Border(top: BorderSide(color: colors.cardBorder)),
        ),
        padding: const EdgeInsets.only(top: 8),
        child: BottomNavigationBar(
          currentIndex: getIndex(),
          onTap: navigate,
          backgroundColor: colors.card,
          selectedItemColor: colors.yellowDark,
          unselectedItemColor: colors.text2.withOpacity(0.5),
          selectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w500),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), activeIcon: Icon(Icons.check_circle), label: 'Attendance'),
            BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), activeIcon: Icon(Icons.restaurant), label: 'Menu'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Bill'),
            BottomNavigationBarItem(icon: Icon(Icons.event_outlined), activeIcon: Icon(Icons.event), label: 'Leave'),
          ],
        ),
      ),
    );
  }
}

class OwnerShell extends StatelessWidget {
  final Widget child;
  const OwnerShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final currentPath = GoRouterState.of(context).uri.path;

    int getIndex() {
      if (currentPath.contains('/owner/attendance')) return 1;
      if (currentPath.contains('/owner/menu')) return 2;
      if (currentPath.contains('/owner/members')) return 3;
      if (currentPath.contains('/owner/bills')) return 4;
      return 0;
    }

    void navigate(int index) {
      switch (index) {
        case 0:
          context.go('/owner/home');
          break;
        case 1:
          context.go('/owner/attendance');
          break;
        case 2:
          context.go('/owner/menu');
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
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: colors.card,
          border: Border(top: BorderSide(color: colors.cardBorder)),
        ),
        padding: const EdgeInsets.only(top: 8),
        child: BottomNavigationBar(
          currentIndex: getIndex(),
          onTap: navigate,
          backgroundColor: colors.card,
          selectedItemColor: colors.yellowDark,
          unselectedItemColor: colors.text2.withOpacity(0.5),
          selectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w500),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.rule), activeIcon: Icon(Icons.rule_folder), label: 'Mark'),
            BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), activeIcon: Icon(Icons.restaurant), label: 'Menu'),
            BottomNavigationBarItem(icon: Icon(Icons.group_outlined), activeIcon: Icon(Icons.group), label: 'Members'),
            BottomNavigationBarItem(icon: Icon(Icons.payments_outlined), activeIcon: Icon(Icons.payments), label: 'Bills'),
          ],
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
        if (path == '/' || path == '/onboarding' || path == '/login' || path == '/register') {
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
        if (path == '/create-mess' || path == '/join-mess' || path == '/register') return null;
        return userProfile.role == 'owner' ? '/create-mess' : '/join-mess';
      }

      // Root path redirects to role main screens
      if (path == '/' || path == '/login' || path == '/register' || path == '/onboarding') {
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
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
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
