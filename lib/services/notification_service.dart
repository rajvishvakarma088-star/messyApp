import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'auth_service.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif = FlutterLocalNotificationsPlugin();
  final AuthService _authService = AuthService();

  static const String channelId = 'gharka_channel';
  static const String channelName = 'GharKa Notifications';

  Future<void> init() async {
    // 1. Request permissions
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Initialize local notifications for foreground display
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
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

    // 3. Listen to foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final android = message.notification?.android;
      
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
        await _authService.updateUserProfile(currentUser.uid, {'fcmToken': token});
      }
    });
  }

  Future<void> saveDeviceToken() async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        final token = await _fcm.getToken();
        if (token != null) {
          await _authService.updateUserProfile(currentUser.uid, {'fcmToken': token});
        }
      }
    } catch (e) {
      print('Error saving FCM device token: $e');
    }
  }

  Future<void> _showLocalNotification({required String title, required String body}) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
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
      DateTime.now().millisecond,
      title,
      body,
      details,
    );
  }

  // Trigger local demo notifications
  Future<void> showLocalAlert(String title, String body) async {
    await _showLocalNotification(title: title, body: body);
  }
}
