import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'solar_engine.dart';

/// Converts true solar time into the time shown on a local clock.
class SolarClock {
  static bool _ready = false;

  static void _ensureReady() {
    if (_ready) return;
    tzdata.initializeTimeZones();
    _ready = true;
  }

  /// Minutes to add to solar time to get clock time on [date].
  static double offsetMinutes({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) {
    final utcOffset = _utcOffsetMinutes(latitude, longitude, date);
    final dayOfYear = SolarEngine.dayOfYear(date);
    return utcOffset - 4 * longitude - SolarEngine.equationOfTimeMinutes(dayOfYear);
  }

  static double _utcOffsetMinutes(double latitude, double longitude, DateTime date) {
    CityPreset? nearest;
    var best = 2.5;
    for (final city in kCityPresets) {
      final dLat = (city.latitude - latitude).abs();
      final dLon = (city.longitude - longitude).abs();
      final distance = dLat > dLon ? dLat : dLon;
      if (distance < best) {
        best = distance;
        nearest = city;
      }
    }
    if (nearest != null) {
      _ensureReady();
      final location = tz.getLocation(nearest.timeZone);
      return tz.TZDateTime(location, date.year, date.month, date.day, 12)
          .timeZoneOffset
          .inMinutes
          .toDouble();
    }

    // Away from the presets the phone is normally in the flat's time zone.
    final device =
        DateTime(date.year, date.month, date.day, 12).timeZoneOffset.inMinutes.toDouble();
    final nautical = (longitude / 15).round() * 60.0;
    return (device - nautical).abs() <= 210 ? device : nautical;
  }
}
