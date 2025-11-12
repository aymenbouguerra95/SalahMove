import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'adhan_player.dart';

final AdhanPlayer _adhanPlayer = AdhanPlayer(); // 👈 جعلها global لتستطيع استخدامها في الـ background

// دالة top-level للتعامل مع الضغط على الإشعار في الخلفية
@pragma('vm:entry-point')
void backgroundNotificationHandler(NotificationResponse details) {
  _adhanPlayer.stop();
}

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    tz.initializeTimeZones(); // تهيئة المناطق الزمنية

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        _adhanPlayer.stop(); // foreground
      },
      onDidReceiveBackgroundNotificationResponse: backgroundNotificationHandler, // background
    );
  }

  Future<void> scheduleAdhanNotification(DateTime prayerTime, String prayerName) async {
    final androidDetails = AndroidNotificationDetails(
  'prayer_channel',
  'Prayer Times',
  channelDescription: 'Notification for prayer times',
  importance: Importance.max,
  priority: Priority.high,
  playSound: true, // ✅ السماح بالإشعار بالظهور
  sound: RawResourceAndroidNotificationSound(''), // فارغ إذا لا تريد صوت النظام
);


    final platformDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      prayerTime.hashCode,
      'وقت الصلاة',
      'حان الآن وقت صلاة $prayerName 🕌',
      tz.TZDateTime.from(prayerTime, tz.local),
      platformDetails,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // شغّل صوت الأذان عند وقت الصلاة
    final now = tz.TZDateTime.now(tz.local);
    if (prayerTime.isAfter(now)) {
      final duration = prayerTime.difference(now);
      Future.delayed(duration, () => _adhanPlayer.play());
    }
  }
  // Add this inside NotificationService class
Future<void> showImmediateNotification(String title, String body) async {
  const androidDetails = AndroidNotificationDetails(
    'prayer_channel',
    'Prayer Times',
    channelDescription: 'Notification for prayer times',
    importance: Importance.max,
    priority: Priority.high,
    fullScreenIntent: true,
    enableVibration: true,
  );

  const platformDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    0,
    title,
    body,
    platformDetails,
  );
}
}
