import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_frequency.dart';

class Income extends Movement {
  const Income({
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
    this.type,
    this.frequency,
  });

  final String? type;
  final IncomeFrequency? frequency;

  @override
  CashFlowDirection get direction => CashFlowDirection.income;
}
