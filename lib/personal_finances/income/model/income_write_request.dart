import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_frequency.dart';

class IncomeWriteRequest {
  const IncomeWriteRequest({
    required this.date,
    required this.currency,
    required this.amount,
    required this.source,
    required this.comments,
    required this.type,
    required this.frequency,
  });

  final DateTime? date;
  final CurrencyCode currency;
  final int amount;
  final String source;
  final String comments;
  final String type;
  final IncomeFrequency frequency;
}
