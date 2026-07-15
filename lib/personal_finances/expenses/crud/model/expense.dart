import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

class Expense {
  static const cashSourceCode = 'CASH';

  const Expense({
    required this.id,
    required this.date,
    required this.money,
    required this.source,
    this.sourceShortDescription,
    this.gmailMessageId,
    this.category,
    this.categoryId,
    this.comments,
    this._recipient,
  });

  final String id;
  final String? gmailMessageId;
  final DateTime? date;
  final Money money;
  final String source;
  final String? sourceShortDescription;
  final String? category;
  final String? categoryId;
  final String? comments;
  final String? _recipient;

  String? get recipient =>
      gmailMessageId?.trim().isNotEmpty == true ? _recipient : null;
}
