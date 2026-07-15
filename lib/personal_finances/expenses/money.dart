class CurrencyCode {
  const CurrencyCode(
    this.code,
    this.symbol, {
    this.name = '',
    this.decimalPrecision = 2,
  });

  static const pen = CurrencyCode('PEN', 'S/');
  static const unknown = CurrencyCode('UNKNOWN', '');

  factory CurrencyCode.fromCode(String? code, {String? symbol}) {
    final normalized = code?.trim().toUpperCase();
    if (normalized == null ||
        normalized.isEmpty ||
        normalized == unknown.code) {
      return unknown;
    }
    return CurrencyCode(normalized, symbol ?? normalized);
  }

  final String code;
  final String symbol;
  final String name;
  final int decimalPrecision;

  bool get isKnown => code != unknown.code;

  @override
  bool operator ==(Object other) => other is CurrencyCode && code == other.code;

  @override
  int get hashCode => code.hashCode;
}

class Money {
  const Money({required this.amount, required this.currency});

  final int amount;
  final CurrencyCode currency;
}
