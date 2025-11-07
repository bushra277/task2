import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;


class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 🔸 تهيئة النظام
  static Future<void> init() async {
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidInitSettings);

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // لما المستخدم يضغط على الإشعار
        debugPrint("🔔 Notification clicked: ${response.payload}");
      },
    );
  }

  /// 🔸 عرض إشعار بسيط
  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'default_channel_id', // لازم يكون فريد
      'Default Channel',
      channelDescription: 'This is the default notification channel',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      actions: [],
      sound: RawResourceAndroidNotificationSound('sound')
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      0, // id فريد لكل إشعار
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// 🔸 جدولة إشعار (يظهر بعد وقت معين)
  /*static Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'scheduled_channel_id',
      'Scheduled Notifications',
      channelDescription: 'Notifications that are scheduled',
      importance: Importance.max,
      priority: Priority.high,
    );

    //tz.TZDateTime
  final tz.TZDateTime tzScheduledTime =
      tz.TZDateTime.from(scheduledTime, tz.local);

  await _notificationsPlugin.zonedSchedule(
    1,
    title,
    body,
    tzScheduledTime, // ✅ النوع الصحيح
    const NotificationDetails(android: androidDetails),
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );

  );
  } */

  /// 🔸 إلغاء كل الإشعارات
  static Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
