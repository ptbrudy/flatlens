/// Reads a number the way people type it: "1200", "1.200", "1,200", "95,50".
///
/// A single separator followed by exactly three digits means thousands, so
/// "1.200" is a rent of 1200 and not of 1.2.
double? parseNumber(String text) {
  var s = text.trim().replaceAll(RegExp(r"[\s'’]"), '');
  if (s.isEmpty) return null;
  final lastDot = s.lastIndexOf('.');
  final lastComma = s.lastIndexOf(',');
  if (lastDot >= 0 && lastComma >= 0) {
    final decimal = lastDot > lastComma ? '.' : ',';
    final thousands = decimal == '.' ? ',' : '.';
    s = s.replaceAll(thousands, '').replaceAll(decimal, '.');
  } else if (RegExp(r'^[1-9]\d{0,2}([.,]\d{3})+$').hasMatch(s)) {
    s = s.replaceAll(RegExp('[.,]'), '');
  } else {
    s = s.replaceAll(',', '.');
  }
  final value = double.tryParse(s);
  return value != null && value.isFinite && value >= 0 ? value : null;
}

/// Shows a stored number for editing: no trailing zeros, empty when zero.
String editableNumber(double value) {
  if (value == 0) return '';
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
}
