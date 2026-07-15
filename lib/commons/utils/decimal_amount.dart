final _decimalPattern = RegExp(r'^(-?)(\d+)(?:\.(\d{1,4}))?$');
const _decimalScales = [1, 10, 100, 1000, 10000];

int parseMinorUnits(String text, {int? precision}) {
  final scale = precision ?? 2;
  RangeError.checkValidIndex(scale, _decimalScales, 'precision');
  final match = _decimalPattern.firstMatch(text.trim());
  if (match == null) throw const FormatException('Invalid decimal amount');
  final fractionDigits = match[3] ?? '';
  final digits = precision == null
      ? fractionDigits
      : fractionDigits.replaceFirst(RegExp(r'0+$'), '');
  if (digits.length > scale) {
    throw const FormatException('Unexpected decimal precision');
  }
  final fraction = digits.padRight(scale, '0');
  final magnitude = BigInt.parse('${match[2]}$fraction');
  if (magnitude > BigInt.from(9007199254740991)) {
    throw const FormatException('Amount exceeds safe integer range');
  }
  return match[1] == '-' ? -magnitude.toInt() : magnitude.toInt();
}

String formatMinorUnits(int units, {int precision = 2}) {
  final scale = _decimalScales[precision];
  final magnitude = units.abs();
  final sign = units < 0 ? '-' : '';
  final whole = '$sign${magnitude ~/ scale}';
  if (precision == 0) return whole;
  final fraction = (magnitude % scale).toString().padLeft(precision, '0');
  return '$whole.$fraction';
}

int? tryParseMinorUnits(String text, {int? precision}) {
  try {
    return parseMinorUnits(text, precision: precision);
  } on FormatException {
    return null;
  }
}
