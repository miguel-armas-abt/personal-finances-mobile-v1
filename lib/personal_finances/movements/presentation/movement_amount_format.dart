import 'package:intl/intl.dart';

String formatExpenseOutflow(
  String magnitude,
  String currencySymbol,
  String locale,
) => _formatCashFlow(magnitude, currencySymbol, locale, '-');

String formatIncomeInflow(
  String magnitude,
  String currencySymbol,
  String locale,
) => _formatCashFlow(magnitude, currencySymbol, locale, '+');

String _formatCashFlow(
  String magnitude,
  String currencySymbol,
  String locale,
  String sign,
) =>
    '$sign ${formatMovementAmount(magnitude, currencySymbol, locale, separator: '')}';

String formatMovementAmount(
  String magnitude,
  String currencySymbol,
  String locale, {
  String separator = ' ',
}) {
  final parts = magnitude.split('.');
  final symbols = NumberFormat.decimalPattern(locale).symbols;
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => symbols.GROUP_SEP,
  );
  final fraction = parts.length == 1 ? '' : '${symbols.DECIMAL_SEP}${parts[1]}';
  return '$currencySymbol$separator$whole$fraction';
}

String formatDailyNet(String amount, String currencySymbol, String locale) {
  if (amount.startsWith('-')) {
    return formatExpenseOutflow(amount.substring(1), currencySymbol, locale);
  }
  return RegExp(r'^0(?:\.0+)?$').hasMatch(amount)
      ? formatMovementAmount(amount, currencySymbol, locale, separator: '')
      : formatIncomeInflow(amount, currencySymbol, locale);
}
