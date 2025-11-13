import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'adhan_player.dart';

final AdhanPlayer _adhanPlayer = AdhanPlayer();

// دالة top-level للتعامل مع الضغط على الإشعار في الخلفية
@pragma('vm:entry-point')
void backgroundNotificationHandler(NotificationResponse details) {
  _adhanPlayer.stop();
}

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    // ✅ 1. طلب الأذونات أولاً
    await requestPermissions();

    // ✅ 2. تهيئة المناطق الزمنية
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Tunis')); // تونس

    // ✅ 3. إعدادات Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // ✅ 4. تهيئة الإشعارات
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        print("🔔 Notification tapped (foreground)");
        _adhanPlayer.stop();
      },
      onDidReceiveBackgroundNotificationResponse: backgroundNotificationHandler,
    );

    // ✅ 5. إنشاء قناة الإشعارات (Android 8.0+)
    await createNotificationChannel();

    print("✅ Notification Service initialized successfully");
  }

  // طلب الأذونات
  Future<void> requestPermissions() async {
    // Android 13+ يحتاج إذن الإشعارات
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // إذن الأذان في الخلفية
    final status = await Permission.scheduleExactAlarm.status;
    if (status.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }

    print("✅ Permissions requested");
  }

  // إنشاء قناة الإشعارات
  Future<void> createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'prayer_channel', // id
      'Prayer Times', // name
      description: 'Notifications for prayer times',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    print("✅ Notification channel created");
  }

  // جدولة إشعار الصلاة
  Future<void> scheduleAdhanNotification(DateTime prayerTime, String prayerName) async {
    try {
      final now = DateTime.now();
      
      // ✅ إذا كان الوقت قد مضى، نجدوله لليوم التالي
      DateTime scheduledTime = prayerTime;
      if (prayerTime.isBefore(now)) {
        scheduledTime = prayerTime.add(Duration(days: 1));
        print("⚠️ Prayer time $prayerName has passed today, scheduling for tomorrow");
      }

      final scheduledDate = tz.TZDateTime.from(scheduledTime, tz.local);
      
      print("📅 Scheduling notification for $prayerName at ${scheduledTime.day}/${scheduledTime.month} ${scheduledTime.hour}:${scheduledTime.minute}");

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'prayer_channel',
        'Prayer Times',
        channelDescription: 'Notification for prayer times',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true, // يظهر على الشاشة المقفلة
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        icon: '@mipmap/ic_launcher',
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await flutterLocalNotificationsPlugin.zonedSchedule(
        prayerName.hashCode, // unique ID
        'وقت الصلاة 🕌',
        'حان الآن وقت صلاة $prayerName',
        scheduledDate,
        platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print("✅ Notification scheduled for $prayerName");

      // ✅ تشغيل الأذان عند الوقت
      final duration = scheduledTime.difference(now);
      if (duration.isNegative == false) {
        Future.delayed(duration, () {
          print("🔊 Playing Adhan for $prayerName");
          _adhanPlayer.play();
        });
      }

    } catch (e) {
      print("❌ Error scheduling notification for $prayerName: $e");
    }
  }

  // إشعار فوري للاختبار
  Future<void> showImmediateNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'prayer_channel',
      'Prayer Times',
      channelDescription: 'Notification for prayer times',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      enableVibration: true,
      playSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      platformDetails,
    );

    print("✅ Immediate notification shown");
  }

  // إلغاء كل الإشعارات المجدولة
  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    print("✅ All notifications cancelled");
  }

  // الحصول على الإشعارات المجدولة
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    final pending = await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    print("📋 Pending notifications: ${pending.length}");
    for (var notification in pending) {
      print("   - ID: ${notification.id}, Title: ${notification.title}, Body: ${notification.body}");
    }
    return pending;
  }
}