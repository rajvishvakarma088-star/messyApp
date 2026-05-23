import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/auth_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final user = ref.watch(userProfileProvider).value;

    // We can list some typical notifications for PG mess context
    final List<Map<String, String>> mockNotifications = [
      {
        'title': 'Daily Attendance Reminder 🌅',
        'body': 'Please mark your attendance for today\'s meals before 9 AM.',
        'time': '7:00 AM',
        'type': 'reminder',
      },
      {
        'title': 'New Bill Generated 🧾',
        'body': 'Your billing ledger for May 2026 is ready. Click to pay.',
        'time': 'Yesterday',
        'type': 'bill',
      },
      if (user?.role == 'member')
        {
          'title': 'Leave Status Approved 🎉',
          'body': 'Your leave request for 26 May - 28 May has been approved.',
          'time': '2 days ago',
          'type': 'leave',
        }
      else
        {
          'title': 'Pending Leave Requests 🏖️',
          'body': 'You have pending leave requests from Anil Rao that need approval.',
          'time': '2 days ago',
          'type': 'leave',
        },
    ];

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: mockNotifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🔔', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('All caught up!', style: AppTextStyles.bodyMedium(context, color: colors.text3)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: mockNotifications.length,
              itemBuilder: (context, index) {
                final notif = mockNotifications[index];
                
                IconData icon = Icons.notifications;
                Color iconColor = colors.yellowDark;

                if (notif['type'] == 'bill') {
                  icon = Icons.receipt_long;
                  iconColor = colors.blue;
                } else if (notif['type'] == 'leave') {
                  icon = Icons.event;
                  iconColor = colors.orange;
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  color: colors.card,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: colors.cardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: iconColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: iconColor, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      notif['title']!,
                                      style: AppTextStyles.bodyLarge(context, color: colors.text),
                                    ),
                                  ),
                                  Text(
                                    notif['time']!,
                                    style: AppTextStyles.caption(context, color: colors.text3),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notif['body']!,
                                style: AppTextStyles.bodyMedium(context, color: colors.text2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
