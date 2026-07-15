import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

String formatBudgetAmount(
  BuildContext context,
  int amount,
  CurrencyCode currency, {
  bool showCurrencyCode = false,
}) {
  final parts = formatMinorUnits(
    amount.abs(),
    precision: currency.decimalPrecision,
  ).split('.');
  final format = NumberFormat.decimalPattern(
    Localizations.localeOf(context).toLanguageTag(),
  );
  final symbols = format.symbols;
  final whole = format.format(int.parse(parts.first));
  final sign = amount < 0 ? symbols.MINUS_SIGN : '';
  final zero = symbols.ZERO_DIGIT.codeUnitAt(0);
  final fraction = parts.length == 1
      ? ''
      : symbols.DECIMAL_SEP +
            String.fromCharCodes(
              parts.last.codeUnits.map((digit) => zero + digit - 48),
            );
  final formatted = '$sign$whole$fraction';
  final label = showCurrencyCode ? currency.code : currency.symbol;
  return label.isEmpty ? formatted : '$label $formatted';
}
