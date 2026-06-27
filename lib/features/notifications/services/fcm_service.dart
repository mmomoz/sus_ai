import 'package:firebase_messaging/firebase_messaging.dart';
import '../../../core/utils/app_logger.dart';

class FcmService {
  final FirebaseMessaging _messaging;

  FcmService(this._messaging);

  Future<void> initialize({
    void Function(RemoteMessage)? onForegroundMessage,
    void Function(RemoteMessage)? onMessageOpenedApp,
  }) async {
    // Request permissions (iOS + Android 13+)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: true,
    );
    AppLogger.firebase('FCM permission: ${settings.authorizationStatus}');

    // Foreground messages
    FirebaseMessaging.onMessage.listen((msg) {
      AppLogger.firebase('FCM foreground: ${msg.messageId}');
      onForegroundMessage?.call(msg);
    });

    // Background message tap
    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      AppLogger.firebase('FCM opened: ${msg.messageId}');
      onMessageOpenedApp?.call(msg);
    });
  }

  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      AppLogger.firebase('FCM token: ${token?.substring(0, 20)}...');
      return token;
    } catch (e) {
      AppLogger.e('FCM getToken failed', e);
      return null;
    }
  }

  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  // Topics for broadcast notifications
  static const String topicEmergencyAlerts = 'emergency_alerts';
  static const String topicAppUpdates = 'app_updates';
}

// Background message handler — must be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.firebase('FCM background: ${message.messageId}');
}
