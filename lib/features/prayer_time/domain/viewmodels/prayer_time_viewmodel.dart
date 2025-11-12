import 'package:daily_sport_app/features/prayer_time/services/location_service.dart';
import 'package:daily_sport_app/features/prayer_time/services/notification_service.dart';
import 'package:daily_sport_app/features/prayer_time/services/prayer_time_service.dart';
import 'package:flutter/material.dart';

class PrayerTimeViewModel extends ChangeNotifier {
  final PrayerTimeService _prayerTimeService = PrayerTimeService();
  final LocationService _locationService = LocationService();

  DateTime? fajr;
  DateTime? dhuhr;
  DateTime? asr;
  DateTime? maghrib;
  DateTime? isha;

  bool isLoading = false;

  Future<void> loadPrayerTimes() async {
  isLoading = true;
  notifyListeners();

  try {
    final position = await _locationService.getUserLocation();
    await _prayerTimeService.calculatePrayerTimes(position);

    fajr = _prayerTimeService.getFajr();
    dhuhr = _prayerTimeService.getDhuhr();
    asr = _prayerTimeService.getAsr();
    maghrib = _prayerTimeService.getMaghrib();
    isha = _prayerTimeService.getIsha();

    // بعد ما تحدد القيم، نعمل جدولة الإشعارات
    final notificationService = NotificationService();
    await notificationService.initNotifications();

    if (fajr != null) await notificationService.scheduleAdhanNotification(fajr!, "الفجر");
    if (dhuhr != null) await notificationService.scheduleAdhanNotification(dhuhr!, "الظهر");
    if (asr != null) await notificationService.scheduleAdhanNotification(asr!, "العصر");
    if (maghrib != null) await notificationService.scheduleAdhanNotification(maghrib!, "المغرب");
    if (isha != null) await notificationService.scheduleAdhanNotification(isha!, "العشاء");

  } catch (e) {
    print('Error getting prayer times: $e');
  }

  isLoading = false;
  notifyListeners();
}

}
