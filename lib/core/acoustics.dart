import 'dart:math' as math;

/// Equivalent continuous level (Leq) of evenly spaced decibel samples.
///
/// Decibels are logarithmic, so they are averaged as energy: nine seconds at
/// 40 dB and one at 80 dB give 70 dB, not 44.
double? equivalentLevel(Iterable<double> samples) {
  var energy = 0.0;
  var count = 0;
  for (final db in samples) {
    energy += math.pow(10, db / 10).toDouble();
    count++;
  }
  if (count == 0) return null;
  return 10 * math.log(energy / count) / math.ln10;
}
