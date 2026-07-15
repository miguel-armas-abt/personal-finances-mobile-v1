import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';

class Expense extends Movement {
  const Expense({
    required super.id,
    required super.date,
    required super.money,
    required super.source,
    super.loanId,
    super.loanMovement,
    super.sourceShortDescription,
    super.gmailMessageId,
    super.comments,
    super.recipient,
    this.category,
    this.categoryId,
  });

  final String? category;
  final String? categoryId;

  @override
  CashFlowDirection get direction => CashFlowDirection.expense;
}
