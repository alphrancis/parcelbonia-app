import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Local (on-device) notifications for box events. Works on Android and iOS
/// while the app is running or alive in the background; there is no server push.
class Notifier {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _id = 0;

  static const _android = AndroidNotificationDetails(
    'parcelbonia_events',
    'Parcel box events',
    channelDescription: 'Deliveries, retrievals, keypad openings, battery and fan alerts',
    importance: Importance.high,
    priority: Priority.high,
  );
  static const _ios = DarwinNotificationDetails(presentAlert: true, presentBanner: true, presentSound: true);

  static Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          ),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      // Tests / unsupported platforms: notifications are simply skipped.
    }
  }

  static Future<void> show(String title, String body) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _id++ & 0x7fffffff,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: _android, iOS: _ios),
      );
    } catch (_) {}
  }
}
