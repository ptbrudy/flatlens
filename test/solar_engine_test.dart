import 'package:flatlens/core/solar_engine.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flatlens/services/compass_service.dart';
import 'package:flutter_test/flutter_test.dart';

SolarAnalysis madrid(double facade, [ObstructionLevel obstruction = ObstructionLevel.open]) =>
    SolarEngine.analyze(
      latitude: 40.4168,
      longitude: -3.7038,
      facadeAzimuth: facade,
      obstruction: obstruction,
      date: DateTime(2026, 3, 1),
    );

void main() {
  group('Sun hours', () {
    test('north of the equator, south gets far more winter sun than north', () {
      expect(madrid(180).cardinalDirection, 'S');
      expect(madrid(180).winterHours, greaterThan(madrid(0).winterHours + 4));
    });

    test('south of the equator it is the other way round', () {
      SolarAnalysis buenosAires(double facade) => SolarEngine.analyze(
            latitude: -34.6037,
            longitude: -58.3816,
            facadeAzimuth: facade,
            obstruction: ObstructionLevel.open,
          );
      expect(buenosAires(0).isSouthernHemisphere, isTrue);
      expect(buenosAires(0).winterHours, greaterThan(buenosAires(180).winterHours + 4));
    });

    test('obstacles only ever take sun away', () {
      final hours = ObstructionLevel.values.map((o) => madrid(180, o)).toList();
      for (int i = 1; i < hours.length; i++) {
        expect(hours[i].summerHours, lessThanOrEqualTo(hours[i - 1].summerHours));
        expect(hours[i].winterHours, lessThanOrEqualTo(hours[i - 1].winterHours));
      }
    });

    test('a second window adds sun without counting any hour twice', () {
      SolarAnalysis flat(List<double> facades) => SolarEngine.analyzeWindows(
            latitude: 40.4168,
            longitude: -3.7038,
            windows: <FlatWindow>[
              for (final f in facades)
                FlatWindow(id: '$f', azimuth: f, obstruction: ObstructionLevel.open),
            ],
          );
      final both = flat(<double>[90, 270]).summerHours;
      expect(both, greaterThan(flat(<double>[90]).summerHours));
      expect(both, lessThan(16));
      expect(flat(<double>[90, 90]).summerHours, flat(<double>[90]).summerHours);
    });

    test('a north window in summer has an early and a late stretch', () {
      expect(madrid(0).summer.ranges.length, 2);
    });
  });

  group('Clock time', () {
    int solarNoon(SolarDay day) =>
        day.arc.reduce((a, b) => a.elevationDegrees > b.elevationDegrees ? a : b).minutesFromMidnight;

    test('Madrid solar noon is 14:16 in June and 13:13 in December', () {
      expect(solarNoon(madrid(180).summer), closeTo(14 * 60 + 16, 6));
      expect(solarNoon(madrid(180).winter), closeTo(13 * 60 + 13, 6));
    });

    test('Madrid sunrise and sunset match the almanac within ten minutes', () {
      // 21 June: 06:44 to 21:48. The model ignores refraction (about 4 min).
      expect(madrid(180).summer.sunrise!, closeTo(6 * 60 + 44, 10));
      expect(madrid(180).summer.sunset!, closeTo(21 * 60 + 48, 10));
    });

    test('Berlin, almost on its time zone meridian, needs little correction in winter', () {
      final berlin = SolarEngine.analyze(
        latitude: 52.52,
        longitude: 13.405,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.open,
      );
      expect(solarNoon(berlin.winter), closeTo(12 * 60 + 5, 6));
    });
  });

  group('Compass', () {
    // Field of 26 µT towards north and 36 µT downwards, as in Spain.
    test('upright phone reports where the rear camera points', () {
      // Facing north: x is east, y is up, z points back at the user (south).
      expect(
        CompassService.headingFrom(ax: 0, ay: 9.8, az: 0, mx: 0, my: -36, mz: -26),
        anyOf(closeTo(0, 0.5), closeTo(360, 0.5)),
      );
      // Facing south: north is behind the camera, towards the user.
      expect(
        CompassService.headingFrom(ax: 0, ay: 9.8, az: 0, mx: 0, my: -36, mz: 26),
        closeTo(180, 0.5),
      );
      // Facing west: north is to the right.
      expect(
        CompassService.headingFrom(ax: 0, ay: 9.8, az: 0, mx: 26, my: -36, mz: 0),
        closeTo(270, 0.5),
      );
    });

    test('flat phone reports where its top edge points', () {
      expect(
        CompassService.headingFrom(ax: 0, ay: 0, az: 9.8, mx: -26, my: 0, mz: -36),
        closeTo(90, 0.5),
      );
    });

    test('tilting past the switch between modes does not jump', () {
      // Facing east while the phone goes from flat to upright.
      for (final (gy, gz) in <(double, double)>[(0.6, 0.8), (0.72, 0.694), (0.9, 0.436)]) {
        final heading = CompassService.headingFrom(
          ax: 0,
          ay: 9.8 * gy,
          az: 9.8 * gz,
          mx: -26,
          my: -36 * gy,
          mz: -36 * gz,
        );
        expect(heading, closeTo(90, 0.5));
      }
    });
  });
}
