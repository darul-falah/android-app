import 'package:prayers_times/prayers_times.dart';
import 'package:flutter/foundation.dart';

class SunriseService {
  // Fetches sunrise time and returns it as a "HH:mm" string.
  Future<String> getSunriseTime() async {
    try {
      final coordinates = Coordinates(19.0760, 72.8777); // Mumbai
      final params = PrayerCalculationMethod.karachi();
      params.madhab = PrayerMadhab.hanafi;

      final prayerTimes = PrayerTimes(
        coordinates: coordinates,
        calculationParameters: params,
        precision: true,
        locationName: 'Asia/Kolkata',
      );
      
      final sunrise = prayerTimes.sunrise;
      if (sunrise != null) {
        return '${sunrise.hour.toString().padLeft(2, '0')}:${sunrise.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      debugPrint('Error fetching sunrise time: $e');
    }
    // Fallback time if API fails
    return '06:26';
  }
}

