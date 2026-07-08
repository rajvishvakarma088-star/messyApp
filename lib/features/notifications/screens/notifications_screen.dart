import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'bill':
        return Icons.receipt_long;
      case 'leave':
        return Icons.event;
      case 'renewal':
        return Icons.autorenew;
      case 'login':
        return Icons.login;
      default:
        return Icons.notifications;
    }
  }

  Color _colorForType(BuildContext context, String type) {
    final colors = context.colors;
    switch (type) {
      case 'bill':
        return colors.blue;
      case 'leave':
        return colors.orange;
      case 'renewal':
        return colors.red;
      case 'login':
        return colors.green;
      default:
        return colors.yellowDark;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final user = ref.watch(userProfileProvider).value;
    final notificationsAsync = ref.watch(myNotificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
        actions: [
          if (user != null && unreadCount > 0)
            TextButton(
              onPressed: () {
                ref.read(notificationServiceProvider).markAllRead(user.uid);
              },
              child: Text(
                'Mark all',
                style: AppTextStyles.caption(
                  context,
                  color: colors.yellowDark,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Text(
                'All caught up!',
                style: AppTextStyles.bodyMedium(context, color: colors.text3),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              final iconColor = _colorForType(context, notification.type);
              final createdAt = DateFormat(
                'd MMM, h:mm a',
              ).format(notification.createdAt);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: notification.isRead ? colors.card : colors.card2,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: notification.isRead
                        ? colors.cardBorder
                        : iconColor.withValues(alpha: 0.32),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    if (user != null && !notification.isRead) {
                      await ref
                          .read(notificationServiceProvider)
                          .markRead(user.uid, notification.id);
                    }
                    if (context.mounted && notification.route != null) {
                      context.push(notification.route!);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _iconForType(notification.type),
                            color: iconColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      notification.title,
                                      style: AppTextStyles.bodyLarge(
                                        context,
                                        color: colors.text,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    createdAt,
                                    style: AppTextStyles.caption(
                                      context,
                                      color: colors.text3,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notification.body,
                                style: AppTextStyles.bodyMedium(
                                  context,
                                  color: colors.text2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final isPermissionError = error.toString().contains(
            'permission-denied',
          );
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isPermissionError
                    ? 'Notifications need updated Firestore rules. Core app actions will still work.'
                    : 'Error loading notifications: $error',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(
                  context,
                  color: colors.text2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
