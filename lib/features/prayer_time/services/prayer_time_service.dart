import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimeService {
  PrayerTimes? prayerTimes;

  Future<void> calculatePrayerTimes(Position position) async {
    final coordinates = Coordinates(position.latitude, position.longitude);
    final params = CalculationMethod.muslim_world_league.getParameters(); // طريقة الحساب
    prayerTimes = PrayerTimes.today(coordinates, params);
  }

  DateTime? getFajr() => prayerTimes?.fajr;
  DateTime? getDhuhr() => prayerTimes?.dhuhr;
  DateTime? getAsr() => prayerTimes?.asr;
  DateTime? getMaghrib() => prayerTimes?.maghrib;
  DateTime? getIsha() => prayerTimes?.isha;
}
