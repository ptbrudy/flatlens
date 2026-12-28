import 'package:flatlens/core/solar_engine.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SolarEngine', () {
    test('Northern hemisphere (Madrid): South gets far more winter sun than North', () {
      final south = SolarEngine.analyze(
        latitude: 40.4168,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.open,
      );
      final north = SolarEngine.analyze(
        latitude: 40.4168,
        facadeAzimuth: 0,
        obstruction: ObstructionLevel.open,
      );

      expect(south.isSouthernHemisphere, isFalse);
      expect(south.cardinalDirection, 'S');
      expect(north.cardinalDirection, 'N');
      expect(south.winterHours, greaterThan(north.winterHours + 4.0));
    });

    test('Southern hemisphere (Buenos Aires): North gets far more winter sun than South', () {
      final north = SolarEngine.analyze(
        latitude: -34.6037,
        facadeAzimuth: 0,
        obstruction: ObstructionLevel.open,
      );
      final south = SolarEngine.analyze(
        latitude: -34.6037,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.open,
      );

      expect(north.isSouthernHemisphere, isTrue);
      expect(north.winterHours, greaterThan(south.winterHours + 4.0));
    });

    test('Obstruction monotonically reduces direct sun hours', () {
      final open = SolarEngine.analyze(
        latitude: 40.4168,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.open,
      );
      final street = SolarEngine.analyze(
        latitude: 40.4168,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.street,
      );
      final courtyard = SolarEngine.analyze(
        latitude: 40.4168,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.courtyard,
      );

      expect(open.summerHours, greaterThanOrEqualTo(street.summerHours));
      expect(street.summerHours, greaterThanOrEqualTo(courtyard.summerHours));
      expect(open.winterHours, greaterThanOrEqualTo(street.winterHours));
      expect(street.winterHours, greaterThanOrEqualTo(courtyard.winterHours));
    });
  });
}
