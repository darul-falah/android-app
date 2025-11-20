import 'dart:async';
import '../models/prayer_time.dart';
import 'sunrise_service.dart';

class PrayerService {
  final SunriseService _sunriseService = SunriseService();

  Future<List<PrayerTime>> getPrayerTimes(DateTime now) async {
    final sunriseTime = await _sunriseService.getSunriseTime();
    
    List<PrayerTime> prayers = [
      PrayerTime(name: 'FAJR', adhanTime: '05:20', iqamahTime: '05:50'),
      PrayerTime(name: 'SUNRISE', adhanTime: sunriseTime, hasIqamah: false),
      PrayerTime(name: 'DHUHR', adhanTime: '12:50', iqamahTime: '13:20'),
      PrayerTime(name: 'ASR', adhanTime: '17:10', iqamahTime: '17:25'),
      PrayerTime(name: 'MAGHRIB', adhanTime: '18:47', iqamahTime: '18:50'),
      PrayerTime(name: 'ISHA', adhanTime: '20:30', iqamahTime: '21:00'),
    ];
    
    // Sort the standard prayers chronologically.
    prayers.sort((a, b) => a.getAdhanDateTime(now).compareTo(b.getAdhanDateTime(now)));

    // Add Jum'ah as the last item with a blank Adhan time.
    prayers.add(PrayerTime(name: 'JUM\'AH', adhanTime: '', iqamahTime: '13:10'));

    return prayers;
  }

  static PrayerTime getCurrentPrayer(DateTime currentTime, List<PrayerTime> prayers) {
    // This logic assumes a pre-sorted list of prayers.
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    PrayerTime currentPrayer = prayers.last;

    for (int i = prayers.length - 1; i >= 0; i--) {
        final prayer = prayers[i];
        final prayerMinutes = prayer.getAdhanDateTime(currentTime).hour * 60 + 
                              prayer.getAdhanDateTime(currentTime).minute;
        if (currentMinutes >= prayerMinutes) {
            currentPrayer = prayer;
            break;
        }
    }
    return currentPrayer;
  }

  static PrayerTime getNextPrayer(DateTime currentTime, List<PrayerTime> prayers) {
    // This logic assumes a pre-sorted list of prayers.
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    
    for (final prayer in prayers) {
      final prayerMinutes = prayer.getAdhanDateTime(currentTime).hour * 60 + 
                           prayer.getAdhanDateTime(currentTime).minute;
      
      if (currentMinutes < prayerMinutes) {
        return prayer;
      }
    }
    
    return prayers.first;
  }

  static Duration getTimeToNextPrayer(DateTime currentTime, List<PrayerTime> prayers) {
    final nextPrayer = getNextPrayer(currentTime, prayers);
    return nextPrayer.getTimeRemaining(currentTime);
  }
}
