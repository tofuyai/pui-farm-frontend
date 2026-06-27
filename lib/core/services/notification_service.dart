import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import '../network/api_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase in background isolate
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FirebaseMessaging get _fcm => FirebaseMessaging.instance;
  FlutterLocalNotificationsPlugin get _localNotif => FlutterLocalNotificationsPlugin();

  Function(String title, String body, Map<String, dynamic>? data)? onNotificationReceived;
  Function(String token)? onTokenRefresh;

  /// Dipanggil saat inisialisasi aplikasi
  Future<void> init() async {
    try {
      // 1. Initialize Firebase Core
      await Firebase.initializeApp();
      
      // 2. Request Permissions
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // 3. Register background handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // 4. Setup Local Notifications (foreground display)
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(requestAlertPermission: true);
      const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
      
      await _localNotif.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          debugPrint('Notification clicked: ${details.payload}');
        },
      );

      // Create high-importance Android channel
      const channel = AndroidNotificationChannel(
        'bird_farm_channel',
        'Bird Farm Notifications',
        description: 'Notifications for Bird Farm tasks',
        importance: Importance.max,
      );

      await _localNotif
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      // 5. Setup foreground message handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Got a message in the foreground: ${message.messageId}');
        _handleForegroundMessage(message);
      });

      // 6. Setup Token Refresh Listener
      _fcm.onTokenRefresh.listen((token) {
        debugPrint('FCM Token refreshed: $token');
        uploadToken(token);
        onTokenRefresh?.call(token);
      });

      // 7. Get initial token
      String? initialToken = await _fcm.getToken();
      if (initialToken != null) {
        debugPrint('FCM Token retrieved: $initialToken');
      }
    } catch (e) {
      debugPrint('[NotificationService] Error initializing Firebase: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      await _localNotif.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'bird_farm_channel',
            'Bird Farm Notifications',
            channelDescription: 'Notifications for Bird Farm tasks',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
      onNotificationReceived?.call(
        notification.title ?? '',
        notification.body ?? '',
        message.data,
      );
    }
  }

  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      debugPrint('[NotificationService] Error getting token: $e');
      return null;
    }
  }

  /// Upload FCM Token ke server
  Future<void> uploadToken(String token) async {
    try {
      await apiService.put('/profile/fcm-token', data: {'fcm_token': token});
      debugPrint('[NotificationService] FCM Token successfully uploaded: $token');
    } catch (e) {
      debugPrint('[NotificationService] Failed to upload FCM token: $e');
    }
  }
}