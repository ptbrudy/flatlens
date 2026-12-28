import 'package:flatlens/core/scoring_engine.dart';
import 'package:flatlens/models/app_settings.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScoringEngine & FlatVisit financials', () {
    test('computes real monthly cost, move-in cash, and price per sqm', () {
      final now = DateTime.now();
      final visit = FlatVisit(
        id: 'v1',
        title: 'Test Flat',
        createdAt: now,
        updatedAt: now,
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
      expect(visit.pricePerSqm, 24);
    });

    test('rewards quiet flat with strong window insulation bonus', () {
      final now = DateTime.now();
      const settings = AppSettings(monthlyBudget: 1200);

      final quietWellInsulated = FlatVisit(
        id: 'q',
        title: 'Quiet',
        createdAt: now,
        updatedAt: now,
        advertisedRent: 900,
        closedWindowAvgDb: 36,
        openWindowAvgDb: 54,
        checklist: const <String, CheckRating>{
          'waterPressure': CheckRating.good,
          'windowsGlazing': CheckRating.good,
        },
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.open,
      );

      final loudPoor = FlatVisit(
        id: 'l',
        title: 'Loud',
        createdAt: now,
        updatedAt: now,
        advertisedRent: 1550,
        closedWindowAvgDb: 64,
        openWindowAvgDb: 68,
        checklist: const <String, CheckRating>{
          'waterPressure': CheckRating.poor,
          'windowsGlazing': CheckRating.poor,
        },
        facadeAzimuth: 0,
        obstruction: ObstructionLevel.courtyard,
      );

      final qScores = ScoringEngine.evaluate(quietWellInsulated, settings);
      final lScores = ScoringEngine.evaluate(loudPoor, settings);

      expect(qScores.silence, greaterThan(lScores.silence + 40));
      expect(qScores.cost, greaterThan(lScores.cost + 40));
      expect(qScores.condition, 100);
      expect(lScores.condition, 15);
      expect(qScores.weightedTotal, greaterThan(lScores.weightedTotal + 40));
    });

    test('changing priority weights recalculates weightedTotal', () {
      final now = DateTime.now();
      final flat = FlatVisit(
        id: 'w',
        title: 'Sunny Expensive',
        createdAt: now,
        updatedAt: now,
        advertisedRent: 1700,
        facadeAzimuth: 180,
        obstruction: ObstructionLevel.open,
        closedWindowAvgDb: 34,
      );

      final lightFocused = ScoringEngine.evaluate(
        flat,
        const AppSettings(
          monthlyBudget: 1200,
          weights: ScoreWeights(light: 5, silence: 5, cost: 1, condition: 1, location: 1),
        ),
      );
      final costFocused = ScoringEngine.evaluate(
        flat,
        const AppSettings(
          monthlyBudget: 1200,
          weights: ScoreWeights(light: 1, silence: 1, cost: 5, condition: 1, location: 1),
        ),
      );

      expect(lightFocused.weightedTotal, greaterThan(costFocused.weightedTotal));
    });
  });
}
