import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

class ExpenseWriteRequest {
  const ExpenseWriteRequest({
    required this.date,
    required this.currency,
    required this.amount,
    required this.source,
    required this.comments,
    this.gmailMessageId,
    this.recipient,
    this.categoryId,
  });

  final String? gmailMessageId;
  final DateTime? date;
  final CurrencyCode currency;
  final int amount;
  final String source;
  final String? categoryId;
  final String comments;
  final String? recipient;
}
