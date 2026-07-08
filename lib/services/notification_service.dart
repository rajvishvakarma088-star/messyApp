import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/utils/date_utils.dart';
import '../models/app_notification_model.dart';
import '../models/member_model.dart';
import '../models/mess_model.dart';
import 'auth_service.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  factory NotificationService() => instance;

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();
  final AuthService _authService = AuthService();
  final Set<String> _sessionLocalKeys = {};
  bool _initialized = false;

  static const String channelId = 'gharka_channel';
  static const String channelName = 'GharKa Notifications';

  Future<void> init() async {
    if (_initialized) return;

    // 1. Request permissions
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // 2. Initialize local notifications for foreground display
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotif.initialize(settings);

    const androidChannel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: 'Meal, leave, billing, and renewal reminders',
      importance: Importance.max,
    );

    await _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);

    // 3. Listen to foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;

      if (notification != null) {
        _showLocalNotification(
          title: notification.title ?? '',
          body: notification.body ?? '',
        );
      }
    });

    // 4. Save device token
    await saveDeviceToken();
    _fcm.onTokenRefresh.listen((token) async {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        await _authService.updateUserProfile(currentUser.uid, {
          'fcmToken': token,
        });
      }
    });

    _initialized = true;
  }

  Future<void> saveDeviceToken() async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        final token = await _fcm.getToken();
        if (token != null) {
          await _authService.updateUserProfile(currentUser.uid, {
            'fcmToken': token,
          });
        }
      }
    } catch (e, st) {
      debugPrint('Error saving FCM device token: $e\n$st');
    }
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.max,
          priority: Priority.high,
        );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotif.show(
      DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      title,
      body,
      details,
    );
  }

  // Surface a local alert immediately.
  Future<void> showLocalAlert(String title, String body) async {
    await _showLocalNotification(title: title, body: body);
  }

  Future<String?> _resolveLinkedUserId({
    required String messId,
    required String memberId,
  }) async {
    try {
      final memberDoc = await _db
          .collection('messes')
          .doc(messId)
          .collection('members')
          .doc(memberId)
          .get();

      if (!memberDoc.exists || memberDoc.data() == null) {
        return null;
      }

      final member = MemberModel.fromJson(memberDoc.data()!, memberDoc.id);
      final linkedUserId = member.userId?.trim() ?? '';
      if (linkedUserId.isEmpty) {
        debugPrint('Notification recipient unresolved for memberId=$memberId');
        return null;
      }

      return linkedUserId;
    } catch (e, st) {
      debugPrint('Notification recipient lookup failed: $e\n$st');
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> _userNotificationsRef(String uid) {
    return _db.collection('users').doc(uid).collection('notifications');
  }

  Stream<List<AppNotificationModel>> streamUserNotifications(String uid) {
    return _userNotificationsRef(uid)
        .orderBy('createdAt', descending: true)
        .limit(80)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => AppNotificationModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createNotification({
    required String recipientId,
    required String title,
    required String body,
    required String type,
    String? route,
    String? senderId,
    String? messId,
    String? actionId,
    String? dedupeKey,
    bool showLocal = false,
  }) async {
    try {
      final notificationsRef = _userNotificationsRef(recipientId);
      final docRef = dedupeKey == null
          ? notificationsRef.doc()
          : notificationsRef.doc(dedupeKey);

      if (dedupeKey != null) {
        final existing = await docRef.get();
        if (existing.exists) {
          if (showLocal && _sessionLocalKeys.add(dedupeKey)) {
            await _showLocalNotification(title: title, body: body);
          }
          return;
        }
      }

      await docRef.set({
        'recipientId': recipientId,
        'title': title,
        'body': body,
        'type': type,
        'route': route,
        'senderId': senderId,
        'messId': messId,
        'actionId': actionId,
        'createdAt': FieldValue.serverTimestamp(),
        'readAt': null,
      });

      if (showLocal && _sessionLocalKeys.add(dedupeKey ?? docRef.id)) {
        await _showLocalNotification(title: title, body: body);
      }
    } catch (e, st) {
      debugPrint('Notification write skipped: $e\n$st');
      if (showLocal && _sessionLocalKeys.add(dedupeKey ?? title)) {
        await _showLocalNotification(title: title, body: body);
      }
    }
  }

  Future<void> markRead(String uid, String notificationId) async {
    try {
      await _userNotificationsRef(
        uid,
      ).doc(notificationId).update({'readAt': FieldValue.serverTimestamp()});
    } catch (e, st) {
      debugPrint('Notification markRead skipped: $e\n$st');
    }
  }

  Future<void> markAllRead(String uid) async {
    try {
      final unreadSnap = await _userNotificationsRef(
        uid,
      ).where('readAt', isNull: true).limit(50).get();

      if (unreadSnap.docs.isEmpty) return;

      final batch = _db.batch();
      for (final doc in unreadSnap.docs) {
        batch.update(doc.reference, {'readAt': FieldValue.serverTimestamp()});
      }
      await batch.commit();
    } catch (e, st) {
      debugPrint('Notification markAllRead skipped: $e\n$st');
    }
  }

  Future<void> notifyLoginSession({
    required String userId,
    required String userName,
    required String userRole,
    MemberModel? member,
    MessModel? mess,
  }) async {
    await saveDeviceToken();

    final today = DateTime.now();
    final todayKey = AppDateUtils.formatDateForDb(today);

    await createNotification(
      recipientId: userId,
      title: 'Welcome back, $userName',
      body:
          'Your mess dashboard is ready with today\'s meals and pending actions.',
      type: 'login',
      route: userRole == 'owner' ? '/owner/home' : '/member/home',
      messId: mess?.id,
      dedupeKey: 'login_$todayKey',
      showLocal: true,
    );

    if (member != null && member.role == 'member' && mess != null) {
      await _notifyMealRenewalIfDue(
        recipientUserId: userId,
        member: member,
        mess: mess,
        today: today,
      );
    }
  }

  Future<void> _notifyMealRenewalIfDue({
    required String recipientUserId,
    required MemberModel member,
    required MessModel mess,
    required DateTime today,
  }) async {
    final joined = DateTime(
      member.joinDate.year,
      member.joinDate.month,
      member.joinDate.day,
    );
    final normalizedToday = DateTime(today.year, today.month, today.day);

    if (joined.isAfter(normalizedToday)) return;

    final completedDays = normalizedToday.difference(joined).inDays + 1;
    final cycleIndex = (completedDays - 1) ~/ 30;
    final cycleDay = ((completedDays - 1) % 30) + 1;

    if (cycleDay < 28) return;

    final completedLabel = cycleDay >= 30 ? '30 days' : '$cycleDay days';

    await createNotification(
      recipientId: recipientUserId,
      title: 'Renew your mess plan',
      body:
          'Your meal cycle has completed $completedLabel at ${mess.name}. Renew to continue without interruption.',
      type: 'renewal',
      route: '/member/bill',
      messId: mess.id,
      dedupeKey: 'renewal_cycle_$cycleIndex',
      showLocal: true,
    );
  }

  Future<void> notifyLeaveRequestSent({
    required String ownerId,
    required String memberId,
    required String memberName,
    required String messId,
    required String leaveId,
    required String fromDate,
    required String toDate,
  }) async {
    await createNotification(
      recipientId: ownerId,
      title: 'New leave request',
      body: '$memberName requested leave from $fromDate to $toDate.',
      type: 'leave',
      route: '/owner/leaves',
      senderId: memberId,
      messId: messId,
      actionId: leaveId,
      dedupeKey: 'leave_request_$leaveId',
    );

    await createNotification(
      recipientId: memberId,
      title: 'Leave request sent',
      body: 'Your leave request was sent to the mess owner for review.',
      type: 'leave',
      route: '/member/leave',
      senderId: memberId,
      messId: messId,
      actionId: leaveId,
      dedupeKey: 'leave_sent_$leaveId',
      showLocal: true,
    );
  }

  Future<void> notifyLeaveReviewed({
    required String memberId,
    required String reviewerId,
    required String messId,
    required String leaveId,
    required bool approved,
  }) async {
    final recipientUserId = await _resolveLinkedUserId(
      messId: messId,
      memberId: memberId,
    );
    if (recipientUserId == null) return;

    await createNotification(
      recipientId: recipientUserId,
      title: approved ? 'Leave approved' : 'Leave rejected',
      body: approved
          ? 'Your leave request has been approved and attendance was updated.'
          : 'Your leave request was rejected by the mess owner.',
      type: 'leave',
      route: '/member/leave',
      senderId: reviewerId,
      messId: messId,
      actionId: leaveId,
      dedupeKey: 'leave_review_${approved ? 'approved' : 'rejected'}_$leaveId',
    );
  }

  Future<void> notifyBillGenerated({
    required String memberId,
    required String ownerId,
    required String messId,
    required String month,
    required double amount,
  }) async {
    final recipientUserId = await _resolveLinkedUserId(
      messId: messId,
      memberId: memberId,
    );
    if (recipientUserId == null) return;

    await createNotification(
      recipientId: recipientUserId,
      title: 'Bill generated',
      body:
          'Your $month mess bill is ready. Amount due: ₹${amount.toStringAsFixed(0)}.',
      type: 'bill',
      route: '/member/bill',
      senderId: ownerId,
      messId: messId,
      actionId: month,
      dedupeKey:
          'bill_generated_${month}_${memberId}_${amount.toStringAsFixed(0)}',
    );
  }

  Future<void> notifyPaymentConfirmed({
    required String memberId,
    required String ownerId,
    required String messId,
    required String month,
    required String method,
    required double amount,
  }) async {
    final recipientUserId = await _resolveLinkedUserId(
      messId: messId,
      memberId: memberId,
    );
    if (recipientUserId == null) return;

    await createNotification(
      recipientId: recipientUserId,
      title: 'Payment confirmed',
      body:
          'Your ₹${amount.toStringAsFixed(0)} payment for $month was marked paid via ${method.toUpperCase()}.',
      type: 'bill',
      route: '/member/bill',
      senderId: ownerId,
      messId: messId,
      actionId: month,
      dedupeKey: 'payment_confirmed_${month}_$memberId',
    );
  }
}
