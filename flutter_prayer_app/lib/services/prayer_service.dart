import '../models/prayer_time.dart';

class PrayerService {
  // Static prayer times matching the image exactly
  static List<PrayerTime> getPrayerTimes() {
    return [
      PrayerTime(name: 'FAJR', adhanTime: '5:41', iqamahTime: '6:21'),
      PrayerTime(name: 'SUNRISE', adhanTime: '7:21', hasIqamah: false),
      PrayerTime(name: 'DHUHR', adhanTime: '12:40', iqamahTime: '12:50'),
      PrayerTime(name: 'ASR', adhanTime: '15:19', iqamahTime: '15:29'),
      PrayerTime(name: 'MAGHRIB', adhanTime: '17:56', iqamahTime: '18:06'),
      PrayerTime(name: 'ISHA', adhanTime: '19:30', iqamahTime: '19:45'),
    ];
  }

  static PrayerTime getCurrentPrayer(DateTime currentTime) {
    final prayers = getPrayerTimes();
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    
    // Find the next upcoming prayer
    for (int i = 0; i < prayers.length; i++) {
      final prayer = prayers[i];
      final prayerMinutes = prayer.getAdhanDateTime().hour * 60 + 
                           prayer.getAdhanDateTime().minute;
      
      // If current time is before this prayer, this is the next prayer
      if (currentMinutes < prayerMinutes) {
        return prayer;
      }
    }
    
    // If all prayers have passed for today, return Fajr for tomorrow
    return prayers.first;
  }

  static PrayerTime getNextPrayer(DateTime currentTime) {
    final prayers = getPrayerTimes();
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    
    for (final prayer in prayers) {
      final prayerMinutes = prayer.getAdhanDateTime().hour * 60 + 
                           prayer.getAdhanDateTime().minute;
      
      if (currentMinutes < prayerMinutes) {
        return prayer;
      }
    }
    
    // If all prayers have passed, return Fajr for next day
    return prayers.first;
  }

  static Duration getTimeToNextPrayer(DateTime currentTime) {
    final nextPrayer = getNextPrayer(currentTime);
    return nextPrayer.getTimeRemaining(currentTime);
  }
}
