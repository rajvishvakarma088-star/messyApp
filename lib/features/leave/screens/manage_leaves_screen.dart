import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/leave_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../models/leave_model.dart';
import '../../../core/utils/date_utils.dart';

class ManageLeavesScreen extends ConsumerWidget {
  const ManageLeavesScreen({super.key});

  Widget _getStatusBadge(BuildContext context, String status) {
    final colors = context.colors;
    Color bg = colors.yellowLight;
    Color text = colors.yellowDark;

    if (status == 'approved') {
      bg = colors.greenLight;
      text = colors.green;
    } else if (status == 'rejected') {
      bg = colors.redLight;
      text = colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.caption(
          context,
          color: text,
        ).copyWith(fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  void _reviewLeave(
    BuildContext context,
    WidgetRef ref,
    LeaveModel leave,
    bool approve,
  ) async {
    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null || userProfile.messId.isEmpty) return;

    final leaveService = ref.read(leaveServiceProvider);

    try {
      if (approve) {
        await leaveService.approveLeave(
          userProfile.messId,
          leave.id,
          userProfile.uid,
        );
        await ref
            .read(notificationServiceProvider)
            .notifyLeaveReviewed(
              memberId: leave.memberId,
              reviewerId: userProfile.uid,
              messId: userProfile.messId,
              leaveId: leave.id,
              approved: true,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Leave request approved!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await leaveService.rejectLeave(
          userProfile.messId,
          leave.id,
          userProfile.uid,
        );
        await ref
            .read(notificationServiceProvider)
            .notifyLeaveReviewed(
              memberId: leave.memberId,
              reviewerId: userProfile.uid,
              messId: userProfile.messId,
              leaveId: leave.id,
              approved: false,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Leave request rejected.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }

      // Refresh streams
      ref.invalidate(pendingLeavesProvider);
      ref.invalidate(allLeavesProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Operation failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final pendingAsync = ref.watch(pendingLeavesProvider);
    final allAsync = ref.watch(allLeavesProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.bg,
        appBar: AppBar(
          title: const Text('Review Leaves'),
          backgroundColor: colors.bg,
          foregroundColor: colors.text,
          elevation: 0,
          bottom: TabBar(
            labelColor: colors.yellowDark,
            unselectedLabelColor: colors.text3,
            indicatorColor: colors.yellow,
            tabs: const [
              Tab(text: 'Pending'),
              Tab(text: 'All History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1st Tab: Pending Requests
            pendingAsync.when(
              data: (pendingList) {
                if (pendingList.isEmpty) {
                  return const Center(
                    child: Text('No pending leave requests. 🎉'),
                  );
                }

                return ListView.builder(
                  itemCount: pendingList.length,
                  itemBuilder: (context, index) {
                    final leave = pendingList[index];
                    return _buildLeaveCard(
                      context,
                      ref,
                      leave,
                      showActions: true,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading pending leaves: $err')),
            ),

            // 2nd Tab: All Requests
            allAsync.when(
              data: (allList) {
                if (allList.isEmpty) {
                  return const Center(
                    child: Text('No leaves history recorded.'),
                  );
                }

                return ListView.builder(
                  itemCount: allList.length,
                  itemBuilder: (context, index) {
                    final leave = allList[index];
                    return _buildLeaveCard(
                      context,
                      ref,
                      leave,
                      showActions: false,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading leaves history: $err')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveCard(
    BuildContext context,
    WidgetRef ref,
    LeaveModel leave, {
    required bool showActions,
  }) {
    final colors = context.colors;
    final formattedFrom = AppDateUtils.formatDisplayDate(
      AppDateUtils.parseDbDate(leave.fromDate),
    );
    final formattedTo = AppDateUtils.formatDisplayDate(
      AppDateUtils.parseDbDate(leave.toDate),
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: colors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.yellowLight,
                      child: Text(
                        leave.memberName.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          color: colors.yellowDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          leave.memberName,
                          style: AppTextStyles.bodyLarge(
                            context,
                            color: colors.text,
                          ),
                        ),
                        Text(
                          'Applied: ${AppDateUtils.formatDisplayDate(leave.appliedAt)}',
                          style: AppTextStyles.caption(
                            context,
                            color: colors.text3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (!showActions) _getStatusBadge(context, leave.status),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Date: $formattedFrom  →  $formattedTo',
              style: AppTextStyles.bodyLarge(context, color: colors.text),
            ),
            const SizedBox(height: 6),
            Text(
              'Reason: ${leave.reason}',
              style: AppTextStyles.bodyMedium(context, color: colors.text2),
            ),
            const SizedBox(height: 4),
            Text(
              'Meal Type: ${leave.leaveType.toUpperCase()}  ·  Duration: ${leave.daysCount} Days',
              style: AppTextStyles.caption(context, color: colors.text3),
            ),
            if (showActions) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Approve',
                      backgroundColor: colors.green,
                      height: 40,
                      onPressed: () => _reviewLeave(context, ref, leave, true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      text: 'Reject',
                      backgroundColor: colors.red,
                      height: 40,
                      onPressed: () => _reviewLeave(context, ref, leave, false),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
