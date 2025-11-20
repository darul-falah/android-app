# Implementation Plan

- [ ] 1. **Create Time Service for IST**
  - Create a new file `lib/services/time_service.dart`.
  - Implement the `IstTimeService` class as designed, to provide the current time in the 'Asia/Kolkata' timezone.
  - *Requirements: 2.1, 2.2*

- [ ] 2. **Create Sunrise Service**
  - Create a new file `lib/services/sunrise_service.dart`.
  - Implement the `SunriseService` class to fetch the sunrise time for Mumbai using the `prayers_times` package.
  - Include error handling to return a fallback time if the package fails.
  - *Requirements: 3.1, 3.2, 3.3*

- [ ] 3. **Update `PrayerTime` Model for IST**
  - Modify the `PrayerTime` class in `lib/models/prayer_time.dart`.
  - The `getAdhanDateTime` and `getIqamahDateTime` methods should now accept a `DateTime` object (`now`) as a parameter.
  - These methods should use the date components from the `now` parameter to construct the `DateTime` for the prayer, ensuring it's in IST.
  - *Requirements: 2.1, 2.2*

- [ ] 4. **Refactor `PrayerService` and Update Prayer Times**
  - Modify `lib/services/prayer_service.dart`.
  - Change `getPrayerTimes` to be an `async` method that returns a `Future<List<PrayerTime>>`.
  - This method will use the `SunriseService` to fetch the sunrise time.
  - It will construct and return a list of prayer times, ensuring the hardcoded values are updated to match the image:
    - **Fajr:** Adhan 05:20, Jama'at 05:50
    - **Dhuhr:** Adhan 12:50, Jama'at 13:20
    - **Asr:** Adhan 17:10, Jama'at 17:25
    - **Maghrib:** Adhan 18:47, Jama'at 18:50
    - **Isha:** Adhan 20:30, Jama'at 21:00
  - The sunrise time will be the dynamic value.
  - Update `getCurrentPrayer`, `getNextPrayer`, and `getTimeToNextPrayer` to correctly handle the IST `DateTime` for comparisons.
  - *Requirements: 1.1-1.5, 3.1, 3.3*

- [ ] 5. **Update UI to Handle Asynchronous Data**
  - In `lib/prayer_times_screen.dart`, refactor the `_PrayerTimesScreenState`.
  - In `initState`, call the asynchronous `PrayerService.getPrayerTimes()` and store the returned `Future`.
  - Use a `FutureBuilder` in the `build` method to handle the UI's loading, data, and error states.
  - Instantiate and use the `IstTimeService` to get the current time for the countdown and current prayer logic.
  - *Requirements: 2.1, 2.2, 3.1, 3.3*

- [ ] 6. **Update and Add Unit Tests**
  - Create test files for `time_service_test.dart` and `sunrise_service_test.dart`.
  - Write unit tests for `IstTimeService` to verify the timezone and for `SunriseService` to test both success and fallback cases.
  - Update existing tests for `PrayerService` and `PrayerTime` to reflect the new timezone-aware logic.
  - *Requirements: 2.1, 2.2, 3.2*
