import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

class ExpenseWriteRequest {
  const ExpenseWriteRequest({
    required this.date,
    required this.currency,
    required this.amount,
    required this.source,
    required this.comments,
    this.categoryId,
  });

  final DateTime? date;
  final CurrencyCode currency;
  final int amount;
  final String source;
  final String? categoryId;
  final String comments;
}
