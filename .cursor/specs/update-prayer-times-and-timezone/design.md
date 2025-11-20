# Design Document

## 1. Overview

This document outlines the technical design for updating the prayer times in the Flutter prayer app. The core requirements are to use hardcoded prayer times as per the provided image, but dynamically fetch the daily sunrise time for Mumbai. All time-related operations will be standardized to India Standard Time (IST).

## 2. Architecture

The architecture will be updated to support both hardcoded data and a dynamic data source. A `TimeService` will ensure all operations are in IST. A new `SunriseService` will be responsible for fetching the sunrise time using the `prayers_times` package. The main `PrayerService` will orchestrate this, combining the hardcoded prayer times with the dynamically fetched sunrise time before passing the data to the UI.

## 3. Components and Interfaces

### 3.1 `TimeService` (New)

A new `IstTimeService` will be created to provide the current time in the 'Asia/Kolkata' timezone. This centralizes timezone logic.

```dart
// In lib/services/time_service.dart
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class IstTimeService {
  IstTimeService() {
    tz.initializeTimeZones();
  }

  DateTime now() {
    final location = tz.getLocation('Asia/Kolkata');
    return tz.TZDateTime.now(location);
  }
}
```

### 3.2 `SunriseService` (New)

This service will fetch the sunrise time for Mumbai.

```dart
// In lib/services/sunrise_service.dart
import 'package:prayers_times/prayers_times.dart';

class SunriseService {
  // Fetches sunrise time and returns it as a "HH:mm" string.
  Future<String> getSunriseTime() async {
    try {
      final coordinates = Coordinates(19.0760, 72.8777);
      final params = PrayerCalculationMethod.karachi();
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
      // Log error if needed
    }
    // Fallback time if API fails
    return '06:26';
  }
}
```

### 3.3 `PrayerService`

The `PrayerService` will be modified to be asynchronous. It will fetch the sunrise time from the `SunriseService` and merge it with the hardcoded list of other prayer times.

```dart
// In lib/services/prayer_service.dart
class PrayerService {
  final SunriseService _sunriseService = SunriseService();

  Future<List<PrayerTime>> getPrayerTimes() async {
    final sunriseTime = await _sunriseService.getSunriseTime();
    
    return [
      PrayerTime(name: 'FAJR', adhanTime: '05:20', iqamahTime: '05:50'),
      PrayerTime(name: 'SUNRISE', adhanTime: sunriseTime, hasIqamah: false),
      PrayerTime(name: 'DHUHR', adhanTime: '12:50', iqamahTime: '13:20'),
      // ... other hardcoded times
    ];
  }
  // ... other methods will be updated to be timezone-aware
}
```

### 3.4 `PrayerTime` Model

The `PrayerTime` model will be updated to take an IST `DateTime` object for its time comparisons, ensuring calculations are correct.

```dart
// In lib/models/prayer_time.dart
class PrayerTime {
  // ... properties
  
  // Method will now require the current IST time.
  DateTime getAdhanDateTime(DateTime now) {
    final parts = adhanTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    // Uses the year, month, day from the passed-in IST time.
    return DateTime(now.year, now.month, now.day, hour, minute);
  }
  
  // ... other methods
}
```

### 3.5 `PrayerTimesScreen` (UI)

The UI will use a `FutureBuilder` to call `PrayerService.getPrayerTimes()` and will display a loading state while waiting for the data. It will also use the `IstTimeService` to get the current time for the countdown timer and current prayer logic.

## 4. Data Models

The `PrayerTime` data model will continue to use `String`s for prayer times to accommodate the hardcoded values.

## 5. Error Handling

The `SunriseService` will contain its own error handling, returning a fallback time if the package fails to retrieve the sunrise time. This ensures the app always has a complete set of prayer times to display.

## 6. Testing Strategy

- Unit tests for `IstTimeService` to verify correct timezone.
- Unit tests for `SunriseService` to mock the `prayers_times` package and test success and fallback cases.
- Unit tests for `PrayerService` to ensure it correctly merges the dynamic sunrise time with hardcoded values.
- Widget tests for `PrayerTimesScreen` to test the `FutureBuilder` states (loading, data, error).
