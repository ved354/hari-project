import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Initialize FCM and request permissions
  Future<void> initialize() async {
    // Request permission (required for iOS and web)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Get FCM token for this device
    if (!kIsWeb) {
      final token = await _fcm.getToken();
      debugPrint('FCM Token: $token');
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
  }

  /// Subscribe to a topic (e.g., 'admin', 'all-users', 'promotions')
  Future<void> subscribeToTopic(String topic) async {
    if (!kIsWeb) {
      await _fcm.subscribeToTopic(topic);
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    if (!kIsWeb) {
      await _fcm.unsubscribeFromTopic(topic);
    }
  }

  /// Get the current FCM token
  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  /// Handle foreground message
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message: ${message.notification?.title}');
    // In a production app, show a local notification or snackbar
  }

  /// Handle message when app opened from notification
  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message opened app: ${message.data}');
    // Navigate to relevant screen based on message data
  }

  /// Check for initial message (app opened from terminated state)
  Future<RemoteMessage?> getInitialMessage() async {
    return await _fcm.getInitialMessage();
  }
}
