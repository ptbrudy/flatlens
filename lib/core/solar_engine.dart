import 'dart:math' as math;

import '../models/visit.dart';
import 'solar_clock.dart';

enum SunProfile {
  morning,
  afternoon,
  allDay,
  low,
}

class SolarPoint {
  const SolarPoint({
    required this.minutesFromMidnight,
    required this.azimuthDegrees,
    required this.elevationDegrees,
    required this.hitsWindow,
  });

  /// Local clock time.
  final int minutesFromMidnight;
  final double azimuthDegrees;
  final double elevationDegrees;
  final bool hitsWindow;
}

/// Stretch of the day with direct sun, in minutes of local clock time.
class SunWindowRange {
  const SunWindowRange({required this.startMinutes, required this.endMinutes});

  final int startMinutes;
  final int endMinutes;

  String get formatted => '${formatMinutes(startMinutes)} – ${formatMinutes(endMinutes)}';

  static String formatMinutes(int totalMinutes) {
    final wrapped = totalMinutes % 1440;
    final h = (wrapped ~/ 60).toString().padLeft(2, '0');
    final m = (wrapped % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}

/// Sun on one day of the year for one or more windows.
class SolarDay {
  const SolarDay({required this.arc, required this.hours, required this.ranges});

  /// Sun above the horizon, in 5-minute steps.
  final List<SolarPoint> arc;
  final double hours;

  /// A north window in summer gets two separate stretches: early and late.
  final List<SunWindowRange> ranges;

  int? get sunrise => arc.isEmpty ? null : arc.first.minutesFromMidnight;
  int? get sunset => arc.isEmpty ? null : arc.last.minutesFromMidnight;
  String? get formatted => ranges.isEmpty ? null : ranges.map((r) => r.formatted).join('\n');
}

class SolarAnalysis {
  const SolarAnalysis({
    required this.summer,
    required this.winter,
    required this.today,
    required this.sunProfile,
    required this.facades,
    required this.latitude,
  });

  final SolarDay summer;
  final SolarDay winter;
  final SolarDay today;
  final SunProfile sunProfile;
  final List<double> facades;
  final double latitude;

  double get summerHours => summer.hours;
  double get winterHours => winter.hours;
  double get todayHours => today.hours;
  double get facadeAzimuth => facades.first;
  String get cardinalDirection => SolarEngine.cardinalFromDegrees(facadeAzimuth);

  /// Each direction once, in window order.
  List<String> get directions =>
      facades.map(SolarEngine.cardinalFromDegrees).toSet().toList();

  bool get isSouthernHemisphere => latitude < 0;
}

class CityPreset {
  const CityPreset({
    required this.name,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
  });

  final String name;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String timeZone;
}

const List<CityPreset> kCityPresets = <CityPreset>[
  CityPreset(name: 'Madrid', countryCode: 'ES', latitude: 40.4168, longitude: -3.7038, timeZone: 'Europe/Madrid'),
  CityPreset(name: 'Barcelona', countryCode: 'ES', latitude: 41.3874, longitude: 2.1686, timeZone: 'Europe/Madrid'),
  CityPreset(name: 'London', countryCode: 'GB', latitude: 51.5072, longitude: -0.1276, timeZone: 'Europe/London'),
  CityPreset(name: 'Paris', countryCode: 'FR', latitude: 48.8566, longitude: 2.3522, timeZone: 'Europe/Paris'),
  CityPreset(name: 'Berlin', countryCode: 'DE', latitude: 52.5200, longitude: 13.4050, timeZone: 'Europe/Berlin'),
  CityPreset(name: 'Milan', countryCode: 'IT', latitude: 45.4642, longitude: 9.1900, timeZone: 'Europe/Rome'),
  CityPreset(name: 'Rome', countryCode: 'IT', latitude: 41.9028, longitude: 12.4964, timeZone: 'Europe/Rome'),
  CityPreset(name: 'Lisbon', countryCode: 'PT', latitude: 38.7223, longitude: -9.1393, timeZone: 'Europe/Lisbon'),
  CityPreset(name: 'São Paulo', countryCode: 'BR', latitude: -23.5505, longitude: -46.6333, timeZone: 'America/Sao_Paulo'),
  CityPreset(name: 'Buenos Aires', countryCode: 'AR', latitude: -34.6037, longitude: -58.3816, timeZone: 'America/Argentina/Buenos_Aires'),
  CityPreset(name: 'New York', countryCode: 'US', latitude: 40.7128, longitude: -74.0060, timeZone: 'America/New_York'),
  CityPreset(name: 'Sydney', countryCode: 'AU', latitude: -33.8688, longitude: 151.2093, timeZone: 'Australia/Sydney'),
];

class SolarEngine {
  static const double windowHalfAcceptanceAngle = 75.0;
  static const int sampleStepMinutes = 5;

  /// Sun reaching a window facing [facadeAzimuth]
  /// (0 = North, 90 = East, 180 = South, 270 = West).
  static SolarAnalysis analyze({
    required double latitude,
    required double longitude,
    required double facadeAzimuth,
    required ObstructionLevel obstruction,
    DateTime? date,
  }) {
    return analyzeWindows(
      latitude: latitude,
      longitude: longitude,
      windows: <FlatWindow>[
        FlatWindow(id: '', azimuth: facadeAzimuth, obstruction: obstruction),
      ],
      date: date,
    );
  }

  /// Sun entering anywhere in the flat; null until a window is measured.
  static SolarAnalysis? forVisit(FlatVisit visit, {DateTime? date}) {
    if (visit.windows.isEmpty) return null;
    return analyzeWindows(
      latitude: visit.latitude,
      longitude: visit.longitude,
      windows: visit.windows,
      date: date,
    );
  }

  static SolarAnalysis analyzeWindows({
    required double latitude,
    required double longitude,
    required List<FlatWindow> windows,
    DateTime? date,
  }) {
    final lat = latitude.clamp(-89.0, 89.0);
    final now = date ?? DateTime.now();
    final june = DateTime(now.year, 6, 21);
    final december = DateTime(now.year, 12, 21);
    final isSouth = lat < 0;

    SolarDay day(DateTime d) => _day(lat, longitude, windows, d);
    final summer = day(isSouth ? december : june);
    final winter = day(isSouth ? june : december);

    return SolarAnalysis(
      summer: summer,
      winter: winter,
      today: day(now),
      sunProfile: _classifyProfile(summer, winter),
      facades: windows.map((w) => normalizeDegrees(w.azimuth)).toList(),
      latitude: lat,
    );
  }

  /// Calculates solar position (azimuth clockwise from North, elevation above horizon)
  /// using standard solar geometry for local solar time.
  static ({double azimuth, double elevation}) sunPosition({
    required double latitudeDegrees,
    required int dayOfYear,
    required int minutesFromMidnight,
  }) {
    final latRad = _degToRad(latitudeDegrees);
    // Declination approximation (Cooper's equation)
    final declRad = _degToRad(23.44 * math.sin(2.0 * math.pi * (284 + dayOfYear) / 365.0));
    final solarHours = minutesFromMidnight / 60.0;
    final hourAngleRad = _degToRad((solarHours - 12.0) * 15.0);

    final sinElev = (math.sin(latRad) * math.sin(declRad)) +
        (math.cos(latRad) * math.cos(declRad) * math.cos(hourAngleRad));
    final elevRad = math.asin(sinElev.clamp(-1.0, 1.0));
    final elevDeg = _radToDeg(elevRad);

    // Azimuth clockwise from North:
    // Using atan2 for quadrant-safe calculation:
    // y = -cos(decl) * sin(hourAngle) (East positive)
    // x = sin(decl) * cos(lat) - cos(decl) * sin(lat) * cos(hourAngle) (North positive)
    final east = -math.cos(declRad) * math.sin(hourAngleRad);
    final north = (math.sin(declRad) * math.cos(latRad)) -
        (math.cos(declRad) * math.sin(latRad) * math.cos(hourAngleRad));
    final azDeg = normalizeDegrees(_radToDeg(math.atan2(east, north)));

    return (azimuth: azDeg, elevation: elevDeg);
  }

  static double normalizeDegrees(double deg) {
    final mod = deg % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  static double angularDistance(double a, double b) {
    final diff = (normalizeDegrees(a) - normalizeDegrees(b)).abs();
    return diff > 180.0 ? 360.0 - diff : diff;
  }

  static String cardinalFromDegrees(double degrees) {
    const dirs = <String>['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final idx = ((normalizeDegrees(degrees) + 22.5) ~/ 45) % 8;
    return dirs[idx];
  }

  static SolarDay _day(
    double latitude,
    double longitude,
    List<FlatWindow> windows,
    DateTime date,
  ) {
    final n = dayOfYear(date);
    final offset = SolarClock.offsetMinutes(
      latitude: latitude,
      longitude: longitude,
      date: date,
    ).round();

    final arc = <SolarPoint>[];
    final ranges = <SunWindowRange>[];
    int? start;
    var last = 0;
    var hits = 0;

    for (int m = 0; m < 1440; m += sampleStepMinutes) {
      final pos = sunPosition(latitudeDegrees: latitude, dayOfYear: n, minutesFromMidnight: m);
      final up = pos.elevation > 0;
      final hit = up &&
          windows.any(
            (w) =>
                pos.elevation >= w.obstruction.horizonAngleDegrees &&
                angularDistance(pos.azimuth, w.azimuth) <= windowHalfAcceptanceAngle,
          );
      final clock = m + offset;
      if (up) {
        arc.add(
          SolarPoint(
            minutesFromMidnight: clock,
            azimuthDegrees: pos.azimuth,
            elevationDegrees: pos.elevation,
            hitsWindow: hit,
          ),
        );
      }
      if (hit) {
        hits++;
        start ??= clock;
        last = clock;
      } else if (start != null) {
        ranges.add(SunWindowRange(startMinutes: start, endMinutes: last + sampleStepMinutes));
        start = null;
      }
    }
    if (start != null) {
      ranges.add(SunWindowRange(startMinutes: start, endMinutes: last + sampleStepMinutes));
    }

    return SolarDay(arc: arc, hours: hits * sampleStepMinutes / 60.0, ranges: ranges);
  }

  static SunProfile _classifyProfile(SolarDay summer, SolarDay winter) {
    if (summer.hours < 1.5 && winter.hours < 1.0) return SunProfile.low;
    if (summer.hours >= 6.0 && winter.hours >= 3.0) return SunProfile.allDay;

    // Compare with solar noon, when the sun is highest, not with 12:00.
    final day = summer.hours > 0 ? summer : winter;
    final noon = day.arc.reduce((a, b) => a.elevationDegrees >= b.elevationDegrees ? a : b);
    final lit = day.arc.where((p) => p.hitsWindow).map((p) => p.minutesFromMidnight).toList();
    final middle = lit.reduce((a, b) => a + b) / lit.length;
    return middle < noon.minutesFromMidnight + 30 ? SunProfile.morning : SunProfile.afternoon;
  }

  /// Difference between sundial and clock through the year (-14 to +16 min).
  static double equationOfTimeMinutes(int dayOfYear) {
    final b = 2 * math.pi * (dayOfYear - 81) / 364;
    return 9.87 * math.sin(2 * b) - 7.53 * math.cos(b) - 1.5 * math.sin(b);
  }

  /// Computed in UTC so that a daylight-saving change never loses a day.
  static int dayOfYear(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(date.year)).inDays + 1;

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;
}
