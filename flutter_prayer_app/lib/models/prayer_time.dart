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
  DateTime getAdhanDateTime() {
    final parts = adhanTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  DateTime? getIqamahDateTime() {
    if (iqamahTime.isEmpty) return null;
    final parts = iqamahTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  bool isCurrentTime(DateTime currentTime) {
    final adhanDT = getAdhanDateTime();
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    final adhanMinutes = adhanDT.hour * 60 + adhanDT.minute;
    
    // Consider current if within the prayer window (until next prayer)
    return currentMinutes >= adhanMinutes;
  }

  Duration getTimeRemaining(DateTime currentTime) {
    final adhanDT = getAdhanDateTime();
    if (currentTime.isBefore(adhanDT)) {
      return adhanDT.difference(currentTime);
    } else {
      // If prayer time has passed today, calculate for tomorrow
      final tomorrow = adhanDT.add(const Duration(days: 1));
      return tomorrow.difference(currentTime);
    }
  }
}
