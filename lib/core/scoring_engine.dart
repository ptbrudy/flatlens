import '../models/app_settings.dart';
import '../models/visit.dart';
import 'solar_engine.dart';

/// Scores per area, 0..100. An area nobody has measured is null: it neither
/// helps nor hurts, and the total is marked as provisional instead.
class VisitScores {
  const VisitScores({
    required this.light,
    required this.silence,
    required this.cost,
    required this.condition,
    required this.location,
    required this.total,
  });

  static const int minimumMeasured = 3;

  final double? light;
  final double? silence;
  final double? cost;
  final double? condition;
  final double? location;

  /// Weighted average of the measured areas; null when nothing is measured.
  final double? total;

  List<double?> get axisValues => <double?>[light, silence, cost, condition, location];
  int get measuredCount => axisValues.where((v) => v != null).length;
  bool get isProvisional => measuredCount < minimumMeasured;
}

class ScoringEngine {
  static VisitScores evaluate(FlatVisit visit, AppSettings settings) {
    final light = _scoreLight(visit);
    final silence = _scoreSilence(visit);
    final cost = _scoreCost(visit, settings.monthlyBudget);
    final condition = _scoreCondition(visit, settings);
    final location = _scoreLocation(visit);

    final w = settings.weights;
    var sum = 0.0;
    var weightSum = 0.0;
    void add(double? score, double weight) {
      if (score == null) return;
      sum += score * weight;
      weightSum += weight;
    }

    add(light, w.light);
    add(silence, w.silence);
    add(cost, w.cost);
    add(condition, w.condition);
    add(location, w.location);

    return VisitScores(
      light: light,
      silence: silence,
      cost: cost,
      condition: condition,
      location: location,
      total: weightSum <= 0 ? null : (sum / weightSum).clamp(0.0, 100.0),
    );
  }

  /// Best first. Flats with few measurements go after the well-measured ones,
  /// so an empty flat can never win.
  static int compare(VisitScores a, VisitScores b) {
    if (a.isProvisional != b.isProvisional) return a.isProvisional ? 1 : -1;
    return (b.total ?? -1).compareTo(a.total ?? -1);
  }

  static double? _scoreLight(FlatVisit visit) {
    final solar = SolarEngine.forVisit(visit);
    if (solar != null) {
      final winterNorm = (solar.winterHours / 6.0).clamp(0.0, 1.0) * 100.0;
      final summerNorm = (solar.summerHours / 8.0).clamp(0.0, 1.0) * 100.0;
      // Winter sun weighs more: it is what keeps a city flat warm and dry.
      return (winterNorm * 0.60) + (summerNorm * 0.40);
    }
    return switch (visit.ratingFor('naturalLight')) {
      CheckRating.good => 85.0,
      CheckRating.fair => 55.0,
      CheckRating.poor => 25.0,
      CheckRating.unknown => null,
    };
  }

  static double? _scoreSilence(FlatVisit visit) {
    final closed = visit.closedWindowAvgDb;
    if (closed == null) return null;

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

    return base.clamp(0.0, 100.0);
  }

  static double? _scoreCost(FlatVisit visit, double monthlyBudget) {
    final real = visit.realMonthlyCost;
    if (visit.advertisedRent <= 0 || monthlyBudget <= 0) return null;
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

  static double? _scoreCondition(FlatVisit visit, AppSettings settings) {
    final scores = settings.visibleChecklist
        .map((item) => visit.ratingFor(item.key))
        .where((r) => r != CheckRating.unknown)
        .map((r) => switch (r) {
              CheckRating.good => 100.0,
              CheckRating.fair => 55.0,
              _ => 15.0,
            })
        .toList();
    if (scores.isEmpty) return null;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  static double? _scoreLocation(FlatVisit visit) {
    final rating = visit.locationRating;
    final commute = visit.commuteMinutes;
    final ratingScore = rating <= 0 ? null : ((rating.clamp(1, 5) - 1) / 4.0) * 100.0;
    final double? commuteScore;
    if (commute <= 0) {
      commuteScore = null;
    } else if (commute <= 15) {
      commuteScore = 100.0;
    } else if (commute <= 30) {
      commuteScore = 100.0 - ((commute - 15) / 15.0) * 25.0;
    } else if (commute <= 75) {
      commuteScore = 75.0 - ((commute - 30) / 45.0) * 55.0;
    } else {
      commuteScore = 20.0;
    }
    if (ratingScore == null) return commuteScore;
    if (commuteScore == null) return ratingScore;
    return (ratingScore + commuteScore) / 2;
  }

  static String noiseBandKey(double db) {
    if (db < 38) return 'quiet';
    if (db < 52) return 'moderate';
    if (db < 65) return 'busy';
    return 'loud';
  }
}
