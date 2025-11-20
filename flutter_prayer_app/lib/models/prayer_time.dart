class PrayerTime {
  final String name;
  final String adhanTime;
  final String iqamahTime;
  final bool hasIqamah;

  PrayerTime({
    required this.name,
    required this.adhanTime,
    this.iqamahTime = '',
    this.hasIqamah = true,
  });

  // Convert time string to DateTime for comparison
  DateTime getAdhanDateTime(DateTime now) {
    if (adhanTime.isEmpty) {
      // Return a time far in the future so it doesn't interfere with "next prayer" logic.
      return DateTime(now.year + 1);
    }
    final parts = adhanTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  DateTime? getIqamahDateTime(DateTime now) {
    if (iqamahTime.isEmpty) return null;
    final parts = iqamahTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  bool isCurrentTime(DateTime currentTime) {
    final adhanDT = getAdhanDateTime(currentTime);
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    final adhanMinutes = adhanDT.hour * 60 + adhanDT.minute;
    
    // Consider current if within the prayer window (until next prayer)
    return currentMinutes >= adhanMinutes;
  }

  Duration getTimeRemaining(DateTime currentTime) {
    final adhanDT = getAdhanDateTime(currentTime);
    if (currentTime.isBefore(adhanDT)) {
      return adhanDT.difference(currentTime);
    } else {
      // If prayer time has passed today, calculate for tomorrow
      final tomorrow = adhanDT.add(const Duration(days: 1));
      return tomorrow.difference(currentTime);
    }
  }
}
