import 'package:intl/intl.dart';

String formatExpenseOutflow(
  String magnitude,
  String currencySymbol,
  String locale,
) {
  final parts = magnitude.split('.');
  final symbols = NumberFormat.decimalPattern(locale).symbols;
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => symbols.GROUP_SEP,
  );
  final fraction = parts.length == 1 ? '' : '${symbols.DECIMAL_SEP}${parts[1]}';
  return '- $currencySymbol$whole$fraction';
}
