import 'package:flatlens/core/acoustics.dart';
import 'package:flatlens/core/number_input.dart';
import 'package:flatlens/core/scoring_engine.dart';
import 'package:flatlens/models/app_settings.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const AppSettings settings = AppSettings(monthlyBudget: 1200);

FlatVisit measured({
  required double rent,
  required double db,
  required double azimuth,
  required CheckRating rating,
}) =>
    makeVisit('m').copyWith(
      advertisedRent: rent,
      noise: <NoiseReading>[NoiseReading(slot: DaySlot.morning, closedAvg: db)],
      windows: <FlatWindow>[
        FlatWindow(id: 'w', azimuth: azimuth, obstruction: ObstructionLevel.open),
      ],
      checklist: <String, CheckRating>{'waterPressure': rating},
    );

void main() {
  test('monthly, move-in and first-year costs', () {
    final visit = makeVisit('v').copyWith(
      areaSqm: 50,
      advertisedRent: 1000,
      communityFees: 80,
      utilitiesEstimate: 120,
      depositMonths: 2,
      agencyFee: 500,
      otherInitialCosts: 100,
    );
    expect(visit.realMonthlyCost, 1200);
    expect(visit.moveInCashNeeded, 3600);
    expect(visit.firstYearCost, 15000);
    expect(visit.pricePerSqm, 24);
  });

  group('Score', () {
    test('a good flat clearly beats a bad one', () {
      final good = ScoringEngine.evaluate(
        measured(rent: 900, db: 34, azimuth: 180, rating: CheckRating.good),
        settings,
      );
      final bad = ScoringEngine.evaluate(
        measured(rent: 1600, db: 64, azimuth: 0, rating: CheckRating.poor),
        settings,
      );
      expect(good.total! - bad.total!, greaterThan(40));
      expect(ScoringEngine.compare(good, bad), lessThan(0));
    });

    test('an empty flat has no score and never beats a measured one', () {
      final empty = ScoringEngine.evaluate(makeVisit('e'), settings);
      final bad = ScoringEngine.evaluate(
        measured(rent: 1600, db: 70, azimuth: 0, rating: CheckRating.poor),
        settings,
      );
      expect(empty.total, isNull);
      expect(empty.measuredCount, 0);
      expect(ScoringEngine.compare(empty, bad), greaterThan(0));
    });

    test('one excellent figure is provisional and ranks after full visits', () {
      final cheap = ScoringEngine.evaluate(makeVisit('c').copyWith(advertisedRent: 300), settings);
      final average = ScoringEngine.evaluate(
        measured(rent: 1200, db: 50, azimuth: 90, rating: CheckRating.fair),
        settings,
      );
      expect(cheap.total, 100);
      expect(cheap.isProvisional, isTrue);
      expect(ScoringEngine.compare(cheap, average), greaterThan(0));
    });

    test('priorities change the total', () {
      final flat = measured(rent: 1700, db: 34, azimuth: 180, rating: CheckRating.good);
      double total(ScoreWeights w) =>
          ScoringEngine.evaluate(flat, settings.copyWith(weights: w)).total!;
      expect(
        total(const ScoreWeights(light: 5, silence: 5, cost: 1)),
        greaterThan(total(const ScoreWeights(light: 1, silence: 1, cost: 5))),
      );
    });

    test('the noisiest part of the day counts', () {
      final visit = makeVisit('n').copyWith(
        noise: const <NoiseReading>[
          NoiseReading(slot: DaySlot.morning, closedAvg: 35, openAvg: 50),
          NoiseReading(slot: DaySlot.night, closedAvg: 58, openAvg: 65),
        ],
      );
      expect(visit.closedWindowAvgDb, 58);
      expect(visit.insulationDeltaDb, 11);
    });

    test('hidden checklist points do not count, custom ones do', () {
      final visit = makeVisit('k').copyWith(
        checklist: const <String, CheckRating>{
          'waterPressure': CheckRating.poor,
          'custom_1': CheckRating.good,
        },
      );
      final custom = settings.copyWith(
        checklist: const <ChecklistItem>[
          ChecklistItem(key: 'waterPressure', visible: false),
          ChecklistItem(key: 'custom_1', label: 'Bike room'),
        ],
      );
      expect(ScoringEngine.evaluate(visit, settings).condition, 15);
      expect(ScoringEngine.evaluate(visit, custom).condition, 100);
    });
  });

  group('Average noise', () {
    test('is an energy average, not an arithmetic one', () {
      expect(equivalentLevel(<double>[...List<double>.filled(9, 40), 80]), closeTo(70, 0.1));
      expect(equivalentLevel(<double>[50, 50, 50]), closeTo(50, 0.001));
      expect(equivalentLevel(<double>[]), isNull);
    });
  });

  group('Typed numbers', () {
    test('understand both thousands and decimal separators', () {
      expect(parseNumber('1200'), 1200);
      expect(parseNumber('1.200'), 1200);
      expect(parseNumber('1,200'), 1200);
      expect(parseNumber('1.200,50'), 1200.5);
      expect(parseNumber('1,200.50'), 1200.5);
      expect(parseNumber('95,5'), 95.5);
      expect(parseNumber('0.125'), 0.125);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('-5'), isNull);
    });

    test('are shown back without losing decimals', () {
      expect(editableNumber(1200), '1200');
      expect(editableNumber(95.5), '95.5');
      expect(editableNumber(0), '');
    });
  });
}
