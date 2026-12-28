import '../models/app_settings.dart';
import '../models/visit.dart';
import 'solar_engine.dart';

class VisitScores {
  const VisitScores({
    required this.light,
    required this.silence,
    required this.cost,
    required this.condition,
    required this.location,
    required this.weightedTotal,
  });

  final double light;
  final double silence;
  final double cost;
  final double condition;
  final double location;
  final double weightedTotal;

  List<double> get axisValues => <double>[light, silence, cost, condition, location];
}

class ScoringEngine {
  static VisitScores evaluate(FlatVisit visit, AppSettings settings) {
    final light = _scoreLight(visit);
    final silence = _scoreSilence(visit);
    final cost = _scoreCost(visit, settings.monthlyBudget);
    final condition = _scoreCondition(visit);
    final location = _scoreLocation(visit);

    final w = settings.weights;
    final weightSum = w.sum <= 0 ? 1.0 : w.sum;
    final total = ((light * w.light) +
            (silence * w.silence) +
            (cost * w.cost) +
            (condition * w.condition) +
            (location * w.location)) /
        weightSum;

    return VisitScores(
      light: light.clamp(0, 100),
      silence: silence.clamp(0, 100),
      cost: cost.clamp(0, 100),
      condition: condition.clamp(0, 100),
      location: location.clamp(0, 100),
      weightedTotal: total.clamp(0, 100),
    );
  }

  static double _scoreLight(FlatVisit visit) {
    if (visit.facadeAzimuth != null) {
      final solar = SolarEngine.analyze(
        latitude: visit.latitude,
        facadeAzimuth: visit.facadeAzimuth!,
        obstruction: visit.obstruction,
      );
      final winterNorm = (solar.winterHours / 6.0).clamp(0.0, 1.0) * 100.0;
      final summerNorm = (solar.summerHours / 8.0).clamp(0.0, 1.0) * 100.0;
      // Winter direct sunlight is prized in dense cities because it prevents damp/cold.
      return (winterNorm * 0.60) + (summerNorm * 0.40);
    }

    // Fallback to checklist naturalLight rating if solar visor not run yet.
    return switch (visit.ratingFor('naturalLight')) {
      CheckRating.good => 85.0,
      CheckRating.fair => 55.0,
      CheckRating.poor => 25.0,
      CheckRating.unknown => 50.0,
    };
  }

  static double _scoreSilence(FlatVisit visit) {
    final closed = visit.closedWindowAvgDb;
    if (closed == null) return 50.0;

    double base;
    if (closed <= 32) {
      base = 100;
    } else if (closed <= 45) {
      // Linearly interpolate 32 -> 100, 45 -> 75
      base = 100 - ((closed - 32) / 13.0) * 25.0;
    } else if (closed <= 55) {
      // Linearly interpolate 45 -> 75, 55 -> 50
      base = 75 - ((closed - 45) / 10.0) * 25.0;
    } else if (closed <= 75) {
      // Linearly interpolate 55 -> 50, 75 -> 10
      base = 50 - ((closed - 55) / 20.0) * 40.0;
    } else {
      base = 10;
    }

    final delta = visit.insulationDeltaDb;
    if (delta != null && delta >= 10) {
      final bonus = ((delta - 10) / 10.0 * 8.0).clamp(0.0, 8.0);
      base += bonus;
    }

    return base.clamp(0, 100);
  }

  static double _scoreCost(FlatVisit visit, double monthlyBudget) {
    final real = visit.realMonthlyCost;
    if (real <= 0 || monthlyBudget <= 0) return 50.0;
    final ratio = real / monthlyBudget;

    if (ratio <= 0.75) {
      return 100.0;
    } else if (ratio <= 1.0) {
      // 0.75 -> 100, 1.00 -> 70
      return 100.0 - ((ratio - 0.75) / 0.25) * 30.0;
    } else if (ratio <= 1.45) {
      // 1.00 -> 70, 1.45 -> 15
      return 70.0 - ((ratio - 1.0) / 0.45) * 55.0;
    }
    return 15.0;
  }

  static double _scoreCondition(FlatVisit visit) {
    final rated = visit.checklist.values.where((r) => r != CheckRating.unknown).toList();
    if (rated.isEmpty) return 50.0;
    double sum = 0;
    for (final rating in rated) {
      sum += switch (rating) {
        CheckRating.good => 100.0,
        CheckRating.fair => 55.0,
        CheckRating.poor => 15.0,
        CheckRating.unknown => 50.0,
      };
    }
    return (sum / rated.length).clamp(0, 100);
  }

  static double _scoreLocation(FlatVisit visit) {
    final ratingScore = ((visit.locationRating.clamp(1, 5) - 1) / 4.0) * 100.0;
    final commute = visit.commuteMinutes;
    double commuteScore;
    if (commute <= 15) {
      commuteScore = 100.0;
    } else if (commute <= 30) {
      commuteScore = 100.0 - ((commute - 15) / 15.0) * 25.0;
    } else if (commute <= 75) {
      commuteScore = 75.0 - ((commute - 30) / 45.0) * 55.0;
    } else {
      commuteScore = 20.0;
    }
    return (ratingScore * 0.5) + (commuteScore * 0.5);
  }

  static String noiseBandKey(double db) {
    if (db < 38) return 'quiet';
    if (db < 52) return 'moderate';
    if (db < 65) return 'busy';
    return 'loud';
  }
}
