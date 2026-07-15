import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart'
    as domain;

({
  String id,
  DateTime? date,
  Money money,
  String? gmailMessageId,
  String source,
  String sourceShortDescription,
  String? loanId,
  domain.LoanMovement? loanMovement,
  String? comments,
  String? recipient,
})
readMovementFields(MovementResponseDto row) {
  final detail = requireValue(row.detail, 'movement detail');
  return (
    id: requireValue(row.id, 'movement ID'),
    date: row.date?.toUtc(),
    money: Money(
      amount: parseMinorUnits(requireValue(row.amount, 'amount')),
      currency: CurrencyCode.fromCode(
        row.currency?.code,
        symbol: row.currency?.symbol,
      ),
    ),
    gmailMessageId: row.gmailMessageId,
    source: requireValue(detail.source_?.code, 'movement source code'),
    sourceShortDescription: requireValue(
      detail.source_?.shortDescription,
      'movement source description',
    ),
    loanId: row.loanId,
    loanMovement: switch (row.loanMovement) {
      LoanMovement.PRINCIPAL => domain.LoanMovement.principal,
      LoanMovement.PAYMENT => domain.LoanMovement.payment,
      null => null,
    },
    comments: detail.comments,
    recipient: detail.recipient,
  );
}
