import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/attendance_provider.dart';
import '../widgets/date_scroller.dart';
import '../widgets/attendance_filter_row.dart';
import '../widgets/attendance_summary_bar.dart';
import '../widgets/member_attendance_row.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final selectedDate = ref.watch(selectedDateProvider);
    final activeFilter = ref.watch(attendanceFilterProvider);

    final membersAsync = ref.watch(messMembersProvider);
    final todayAttendanceAsync = ref.watch(todayAttendanceProvider);
    final messAsync = ref.watch(currentMessProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: Column(
        children: [
          const DateScroller(),
          const AttendanceFilterRow(),
          const AttendanceSummaryBar(),
          Expanded(
            child: membersAsync.when(
              data: (membersList) {
                // Filter out non-residents (roles other than 'member' or inactive ones)
                final activeResidents = membersList
                    .where((m) => m.isActive && m.role == 'member')
                    .toList();

                if (activeResidents.isEmpty) {
                  return const Center(
                    child: Text('No active residents in this mess.'),
                  );
                }

                return todayAttendanceAsync.when(
                  data: (recordsList) {
                    final recordsMap = {
                      for (var r in recordsList) r.memberId: r,
                    };

                    // Filter records based on selected filter
                    final filteredResidents = activeResidents.where((m) {
                      final rec = recordsMap[m.id];
                      final morning = rec?.morningStatus ?? 'pending';
                      final evening = rec?.eveningStatus ?? 'pending';

                      if (activeFilter == 'Ate') {
                        return morning == 'ate' || evening == 'ate';
                      }
                      if (activeFilter == 'Skip') {
                        return morning == 'skip' || evening == 'skip';
                      }
                      if (activeFilter == 'Leave') {
                        return morning == 'leave' || evening == 'leave';
                      }
                      return true; // 'All'
                    }).toList();

                    if (filteredResidents.isEmpty) {
                      return const Center(
                        child: Text('No residents match the active filter.'),
                      );
                    }

                    final mess = messAsync.value;
                    final priceFull = mess?.monthlyPlanFull ?? 0.0;
                    final priceHalf = mess?.monthlyPlanHalf ?? 0.0;

                    return ListView.builder(
                      itemCount: filteredResidents.length,
                      itemBuilder: (context, index) {
                        final member = filteredResidents[index];
                        final record = recordsMap[member.id];
                        final planPrice = member.plan == 'half'
                            ? priceHalf
                            : priceFull;

                        return MemberAttendanceRow(
                          member: member,
                          record: record,
                          planPrice: planPrice,
                          onToggle: (meal, status) async {
                            final attendanceService = ref.read(
                              attendanceServiceProvider,
                            );
                            final currentUser = ref
                                .read(userProfileProvider)
                                .value;

                            if (mess == null || currentUser == null) return;

                            try {
                              await attendanceService.markAttendance(
                                messId: mess.id,
                                date: selectedDate,
                                memberId: member.id,
                                meal: meal,
                                status: status,
                                markedBy: currentUser.uid,
                                memberName: member.name,
                              );
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to update: $e'),
                                    backgroundColor: colors.red,
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) =>
                      Center(child: Text('Error loading records: $err')),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading residents: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
