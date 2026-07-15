import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

abstract class Movement {
  static const cashSourceCode = 'CASH';

  const Movement({
    required this.id,
    required this.date,
    required this.money,
    required this.source,
    this.loanId,
    this.loanMovement,
    this.sourceShortDescription,
    this.gmailMessageId,
    this.comments,
    this._recipient,
  });

  final String id;
  final String? gmailMessageId;
  final DateTime? date;
  final Money money;
  final String source;
  final String? loanId;
  final LoanMovement? loanMovement;
  final String? sourceShortDescription;
  final String? comments;
  final String? _recipient;

  CashFlowDirection get direction;
  bool get isIncome => direction == CashFlowDirection.income;

  String? get recipient =>
      gmailMessageId?.trim().isNotEmpty == true ? _recipient : null;
}
