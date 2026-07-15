import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';

abstract interface class ExpenseWriter {
  Future<String> create(ExpenseWriteRequest request);

  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  });

  Future<void> delete(String expenseId);
}
