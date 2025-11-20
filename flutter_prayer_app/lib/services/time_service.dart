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
