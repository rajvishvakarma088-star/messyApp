import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification_model.dart';
import '../services/notification_service.dart';
import 'auth_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

final myNotificationsProvider = StreamProvider<List<AppNotificationModel>>((
  ref,
) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null) return Stream.value([]);

  return ref
      .watch(notificationServiceProvider)
      .streamUserNotifications(userProfile.uid);
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(myNotificationsProvider).value ?? [];
  return notifications.where((notification) => !notification.isRead).length;
});
