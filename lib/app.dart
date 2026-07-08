import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'core/utils/date_utils.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/member_provider.dart';
import 'providers/mess_provider.dart';
import 'providers/notification_provider.dart';
import 'core/theme/app_theme.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  String? _lastNotificationSyncKey;
  String? _lastMemberLinkSyncKey;
  final Set<String> _knownNotificationIds = {};
  bool _notificationsHydrated = false;

  void _listenForNotificationAlerts() {
    ref.listen(myNotificationsProvider, (previous, next) {
      final notifications = next.value;
      if (notifications == null) return;

      final currentUser = ref.read(userProfileProvider).value;

      if (!_notificationsHydrated) {
        _knownNotificationIds.addAll(
          notifications.map((notification) => notification.id),
        );
        _notificationsHydrated = true;
        return;
      }

      final newUnread = notifications.where((notification) {
        if (notification.isRead) return false;
        if (_knownNotificationIds.contains(notification.id)) return false;
        if (notification.senderId == currentUser?.uid) return false;
        if (notification.type == 'login' || notification.type == 'renewal') {
          return false;
        }
        return true;
      }).toList();

      _knownNotificationIds.addAll(
        notifications.map((notification) => notification.id),
      );

      for (final notification in newUnread.take(3)) {
        unawaited(
          ref
              .read(notificationServiceProvider)
              .showLocalAlert(notification.title, notification.body),
        );
      }
    });
  }

  void _scheduleNotificationSync() {
    final user = ref.watch(userProfileProvider).value;
    if (user == null) return;

    final memberAsync = ref.watch(currentMemberProvider);
    final messAsync = ref.watch(currentMessProvider);

    if (user.messId.isNotEmpty &&
        (memberAsync.isLoading || messAsync.isLoading)) {
      return;
    }

    final todayKey = AppDateUtils.formatDateForDb(DateTime.now());
    final syncKey =
        '${user.uid}_${user.messId}_${memberAsync.value?.id}_${messAsync.value?.id}_$todayKey';

    if (_lastNotificationSyncKey == syncKey) return;
    _lastNotificationSyncKey = syncKey;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(notificationServiceProvider)
          .notifyLoginSession(
            userId: user.uid,
            userName: user.name,
            userRole: user.role,
            member: memberAsync.value,
            mess: messAsync.value,
          );
    });
  }

  void _syncMemberLink() {
    final user = ref.watch(userProfileProvider).value;
    final member = ref.watch(currentMemberProvider).value;

    if (user == null || member == null || user.messId.isEmpty) return;

    final needsUserLink = (user.memberId ?? '') != member.id;
    final needsMemberLink = (member.userId ?? '') != user.uid;
    final memberClaimedByAnotherUser =
        (member.userId ?? '').isNotEmpty && member.userId != user.uid;
    if (memberClaimedByAnotherUser) return;
    if (!needsUserLink && !needsMemberLink) return;

    final syncKey =
        '${user.uid}_${user.messId}_${user.memberId ?? ''}_${member.id}_${member.userId ?? ''}';
    if (_lastMemberLinkSyncKey == syncKey) return;
    _lastMemberLinkSyncKey = syncKey;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      try {
        if (needsUserLink) {
          await ref.read(authServiceProvider).updateUserProfile(user.uid, {
            'memberId': member.id,
          });
        }

        if (needsMemberLink) {
          await ref
              .read(memberServiceProvider)
              .linkMemberToUser(user.messId, member.id, user.uid);
        }

        ref.invalidate(userProfileProvider);
        ref.invalidate(currentMemberProvider);
        ref.invalidate(messMembersProvider);
      } catch (e, st) {
        debugPrint('Member link sync skipped: $e\n$st');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeProvider);

    _listenForNotificationAlerts();
    _syncMemberLink();
    _scheduleNotificationSync();

    return MaterialApp.router(
      title: 'GharKa Mess',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getLightTheme(),
      darkTheme: AppTheme.getDarkTheme(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
