import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../get_it_setup.dart';
import '../database/local_storage.dart';

class NotificationManager {
  final FlutterLocalNotificationsPlugin _plugin;
  static const String channelId = 'geofence_channel';
  static const String channelName = 'Geofence Entry Notifications';

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  NotificationManager(this._plugin);

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        navigatorKey.currentState?.pushNamed('/notifications');
      },
    );

    final androidChannel = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidChannel != null) {
      await androidChannel.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: 'Triggers notification when entering saved locations',
          importance: Importance.max,
        ),
      );
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    final storage = getIt<LocalStorage>();
    if (!storage.isNotificationsEnabled()) {
      return;
    }
    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _plugin.show(id, title, body, platformDetails);
  }
}
