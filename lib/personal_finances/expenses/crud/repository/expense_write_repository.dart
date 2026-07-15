import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/mapper/expense_request_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';

class ExpenseWriteRepository implements ExpenseWriter {
  ExpenseWriteRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getExpenseApi();

  final ApiTransport _transport;
  final ExpenseApi _api;

  @override
  Future<String> create(ExpenseWriteRequest request) =>
      _transport.run(() async {
        final response = await _api.saveExpense(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('saveExpense'),
          expenseSaveRequestDto: toSaveExpenseDto(request),
        );
        return requireValue(response.data?.expenseId, 'expense ID');
      });

  @override
  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  }) => _transport.run(() async {
    await _api.updateExpense(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('updateExpense'),
      expenseId: expenseId,
      expenseUpdateRequestDto: toUpdateExpenseDto(request),
    );
  });

  @override
  Future<void> delete(String expenseId) => _transport.run(() async {
    await _api.deleteExpense(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('deleteExpense'),
      expenseId: expenseId,
    );
  });
}
