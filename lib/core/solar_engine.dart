import 'dart:math' as math;

import '../models/visit.dart';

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

  final int minutesFromMidnight;
  final double azimuthDegrees;
  final double elevationDegrees;
  final bool hitsWindow;
}

class SunWindowRange {
  const SunWindowRange({
    required this.startMinutes,
    required this.endMinutes,
  });

  final int startMinutes;
  final int endMinutes;

  String get formatted => '${_fmt(startMinutes)} – ${_fmt(endMinutes)}';

  static String _fmt(int totalMinutes) {
    final clamped = totalMinutes.clamp(0, 1439);
    final h = (clamped ~/ 60).toString().padLeft(2, '0');
    final m = (clamped % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class SolarAnalysis {
  const SolarAnalysis({
    required this.summerHours,
    required this.winterHours,
    required this.todayHours,
    required this.summerWindow,
    required this.winterWindow,
    required this.cardinalDirection,
    required this.sunProfile,
    required this.summerArc,
    required this.winterArc,
    required this.todayArc,
    required this.facadeAzimuth,
    required this.latitude,
    required this.obstruction,
  });

  final double summerHours;
  final double winterHours;
  final double todayHours;
  final SunWindowRange? summerWindow;
  final SunWindowRange? winterWindow;
  final String cardinalDirection;
  final SunProfile sunProfile;
  final List<SolarPoint> summerArc;
  final List<SolarPoint> winterArc;
  final List<SolarPoint> todayArc;
  final double facadeAzimuth;
  final double latitude;
  final ObstructionLevel obstruction;

  bool get isSouthernHemisphere => latitude < 0;
}

class CityPreset {
  const CityPreset({
    required this.name,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String countryCode;
  final double latitude;
  final double longitude;
}

const List<CityPreset> kCityPresets = <CityPreset>[
  CityPreset(name: 'Madrid', countryCode: 'ES', latitude: 40.4168, longitude: -3.7038),
  CityPreset(name: 'Barcelona', countryCode: 'ES', latitude: 41.3874, longitude: 2.1686),
  CityPreset(name: 'London', countryCode: 'GB', latitude: 51.5072, longitude: -0.1276),
  CityPreset(name: 'Paris', countryCode: 'FR', latitude: 48.8566, longitude: 2.3522),
  CityPreset(name: 'Berlin', countryCode: 'DE', latitude: 52.5200, longitude: 13.4050),
  CityPreset(name: 'Milan', countryCode: 'IT', latitude: 45.4642, longitude: 9.1900),
  CityPreset(name: 'Rome', countryCode: 'IT', latitude: 41.9028, longitude: 12.4964),
  CityPreset(name: 'Lisbon', countryCode: 'PT', latitude: 38.7223, longitude: -9.1393),
  CityPreset(name: 'São Paulo', countryCode: 'BR', latitude: -23.5505, longitude: -46.6333),
  CityPreset(name: 'Buenos Aires', countryCode: 'AR', latitude: -34.6037, longitude: -58.3816),
  CityPreset(name: 'New York', countryCode: 'US', latitude: 40.7128, longitude: -74.0060),
  CityPreset(name: 'Sydney', countryCode: 'AU', latitude: -33.8688, longitude: 151.2093),
];

class SolarEngine {
  static const double windowHalfAcceptanceAngle = 75.0;
  static const int sampleStepMinutes = 10;

  /// Computes a full solar analysis for a window facing [facadeAzimuth]
  /// (0 = North, 90 = East, 180 = South, 270 = West).
  static SolarAnalysis analyze({
    required double latitude,
    required double facadeAzimuth,
    required ObstructionLevel obstruction,
    DateTime? date,
  }) {
    final normLat = latitude.clamp(-89.0, 89.0);
    final normFacade = normalizeDegrees(facadeAzimuth);
    final now = date ?? DateTime.now();
    final dayOfYear = _dayOfYear(now);

    // Local meteorological/astronomical summer vs winter solstice day of year.
    final isSouth = normLat < 0;
    final summerDay = isSouth ? 355 : 172;
    final winterDay = isSouth ? 172 : 355;

    final summerArc = _sampleDay(
      latitude: normLat,
      dayOfYear: summerDay,
      facadeAzimuth: normFacade,
      obstruction: obstruction,
    );
    final winterArc = _sampleDay(
      latitude: normLat,
      dayOfYear: winterDay,
      facadeAzimuth: normFacade,
      obstruction: obstruction,
    );
    final todayArc = _sampleDay(
      latitude: normLat,
      dayOfYear: dayOfYear,
      facadeAzimuth: normFacade,
      obstruction: obstruction,
    );

    final summerHours = _hoursFromArc(summerArc);
    final winterHours = _hoursFromArc(winterArc);
    final todayHours = _hoursFromArc(todayArc);
    final summerWindow = _windowRangeFromArc(summerArc);
    final winterWindow = _windowRangeFromArc(winterArc);

    return SolarAnalysis(
      summerHours: summerHours,
      winterHours: winterHours,
      todayHours: todayHours,
      summerWindow: summerWindow,
      winterWindow: winterWindow,
      cardinalDirection: cardinalFromDegrees(normFacade),
      sunProfile: _classifyProfile(summerArc, winterArc),
      summerArc: summerArc,
      winterArc: winterArc,
      todayArc: todayArc,
      facadeAzimuth: normFacade,
      latitude: normLat,
      obstruction: obstruction,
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

  static List<SolarPoint> _sampleDay({
    required double latitude,
    required int dayOfYear,
    required double facadeAzimuth,
    required ObstructionLevel obstruction,
  }) {
    final minElev = obstruction.horizonAngleDegrees;
    final points = <SolarPoint>[];
    for (int m = 0; m < 1440; m += sampleStepMinutes) {
      final pos = sunPosition(
        latitudeDegrees: latitude,
        dayOfYear: dayOfYear,
        minutesFromMidnight: m,
      );
      if (pos.elevation <= 0) continue;
      final hits = pos.elevation >= minElev &&
          angularDistance(pos.azimuth, facadeAzimuth) <= windowHalfAcceptanceAngle;
      points.add(
        SolarPoint(
          minutesFromMidnight: m,
          azimuthDegrees: pos.azimuth,
          elevationDegrees: pos.elevation,
          hitsWindow: hits,
        ),
      );
    }
    return points;
  }

  static double _hoursFromArc(List<SolarPoint> arc) {
    final hitCount = arc.where((p) => p.hitsWindow).length;
    return (hitCount * sampleStepMinutes) / 60.0;
  }

  static SunWindowRange? _windowRangeFromArc(List<SolarPoint> arc) {
    final hits = arc.where((p) => p.hitsWindow).toList();
    if (hits.isEmpty) return null;
    return SunWindowRange(
      startMinutes: hits.first.minutesFromMidnight,
      endMinutes: hits.last.minutesFromMidnight + sampleStepMinutes,
    );
  }

  static SunProfile _classifyProfile(List<SolarPoint> summerArc, List<SolarPoint> winterArc) {
    final summerHits = summerArc.where((p) => p.hitsWindow).toList();
    final winterHits = winterArc.where((p) => p.hitsWindow).toList();
    final combined = summerHits.isNotEmpty ? summerHits : winterHits;
    if (summerHits.length * sampleStepMinutes < 90 && winterHits.length * sampleStepMinutes < 60) {
      return SunProfile.low;
    }
    final avgMin = combined.map((p) => p.minutesFromMidnight).reduce((a, b) => a + b) /
        combined.length;
    final durationHours = (summerHits.length * sampleStepMinutes) / 60.0;
    if (durationHours >= 6.0 && winterHits.length * sampleStepMinutes >= 180) {
      return SunProfile.allDay;
    }
    if (avgMin < 12 * 60 + 30) {
      return SunProfile.morning;
    }
    return SunProfile.afternoon;
  }

  static int _dayOfYear(DateTime date) {
    final first = DateTime(date.year, 1, 1);
    return date.difference(first).inDays + 1;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;
}
