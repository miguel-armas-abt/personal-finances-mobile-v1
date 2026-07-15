import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/mapper/movement_fields_mapper.dart';

Expense mapExpense(MovementResponseDto row) {
  if (row.direction != TransactionDirection.EXPENSE) {
    throw const FormatException('Expected an expense');
  }
  final fields = readMovementFields(row);
  return Expense(
    id: fields.id,
    date: fields.date,
    money: fields.money,
    gmailMessageId: fields.gmailMessageId,
    source: fields.source,
    sourceShortDescription: fields.sourceShortDescription,
    loanId: fields.loanId,
    loanMovement: fields.loanMovement,
    comments: fields.comments,
    recipient: fields.recipient,
    category: row.detail?.category,
    categoryId: row.detail?.categoryId,
  );
}
