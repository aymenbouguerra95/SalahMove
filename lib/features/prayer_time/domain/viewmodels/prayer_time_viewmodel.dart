import 'package:daily_sport_app/features/prayer_time/services/location_service.dart';
import 'package:daily_sport_app/features/prayer_time/services/notification_service.dart';
import 'package:daily_sport_app/features/prayer_time/services/prayer_time_service.dart';
import 'package:flutter/material.dart';

class PrayerTimeViewModel extends ChangeNotifier {
  final PrayerTimeService _prayerTimeService = PrayerTimeService();
  final LocationService _locationService = LocationService();
  final NotificationService _notificationService = NotificationService();

  DateTime? fajr;
  DateTime? dhuhr;
  DateTime? asr;
  DateTime? maghrib;
  DateTime? isha;

  bool isLoading = false;
  String? errorMessage;

  Future<void> loadPrayerTimes() async {
    isLoading = true;
    notifyListeners();

    try {
      print("🔄 Loading prayer times...");

      // ✅ 1. الحصول على الموقع
      final position = await _locationService.getUserLocation();
      print("📍 Location: ${position.latitude}, ${position.longitude}");

      // ✅ 2. حساب أوقات الصلاة
      await _prayerTimeService.calculatePrayerTimes(position);

      fajr = _prayerTimeService.getFajr();
      dhuhr = _prayerTimeService.getDhuhr();
      asr = _prayerTimeService.getAsr();
      maghrib = _prayerTimeService.getMaghrib();
      isha = _prayerTimeService.getIsha();

      print("✅ Prayer times calculated:");
      print("   الفجر: ${fajr?.hour}:${fajr?.minute}");
      print("   الظهر: ${dhuhr?.hour}:${dhuhr?.minute}");
      print("   العصر: ${asr?.hour}:${asr?.minute}");
      print("   المغرب: ${maghrib?.hour}:${maghrib?.minute}");
      print("   العشاء: ${isha?.hour}:${isha?.minute}");

      // ✅ 3. تهيئة الإشعارات
      await _notificationService.initNotifications();
      print("✅ Notifications initialized");

      // ✅ 4. إلغاء الإشعارات القديمة
      await _notificationService.cancelAllNotifications();
      print("✅ Old notifications cancelled");

      // ✅ 5. جدولة الإشعارات الجديدة
      if (fajr != null) {
        await _notificationService.scheduleAdhanNotification(fajr!, "الفجر");
      }
      if (dhuhr != null) {
        await _notificationService.scheduleAdhanNotification(dhuhr!, "الظهر");
      }
      if (asr != null) {
        await _notificationService.scheduleAdhanNotification(asr!, "العصر");
      }
      if (maghrib != null) {
        await _notificationService.scheduleAdhanNotification(maghrib!, "المغرب");
      }
      if (isha != null) {
        await _notificationService.scheduleAdhanNotification(isha!, "العشاء");
      }

      print("✅ All notifications scheduled");

      // ✅ 6. عرض الإشعارات المجدولة
      await _notificationService.getPendingNotifications();

      errorMessage = null;

    } catch (e) {
      print('❌ Error loading prayer times: $e');
      errorMessage = 'حدث خطأ في تحميل أوقات الصلاة';
    }

    isLoading = false;
    notifyListeners();
  }

  // دالة لاختبار الإشعارات
  Future<void> testNotification() async {
    await _notificationService.showImmediateNotification(
      'اختبار الإشعار',
      'هذا إشعار تجريبي للتأكد من عمل الإشعارات',
    );
    print("🧪 Test notification sent");
  }
}