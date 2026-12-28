import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    await plugin.initialize(
      settings: const InitializationSettings(),
    );
  }

  static Future<void> showReminder(
    String title,
    String message,
  ) async {
    final web = plugin.resolvePlatformSpecificImplementation<
        WebFlutterLocalNotificationsPlugin>();

    if (web == null) {
      throw Exception('Web notifications are unavailable.');
    }

    if (web.permissionStatus != WebNotificationPermission.granted) {
      final granted =
          await web.requestNotificationsPermission() ?? false;

      if (!granted) {
        throw Exception('Please allow browser notifications.');
      }
    }

    await plugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: message,
      notificationDetails: const NotificationDetails(),
    );
  }
}