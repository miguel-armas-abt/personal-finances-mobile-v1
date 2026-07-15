import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';

final expenseActionsProvider = Provider<ExpenseActions>(
  (ref) => ExpenseActions(
    ref.watch(expenseWriterProvider),
    () => ref.read(movementRevisionProvider.notifier).increment(),
  ),
);

class ExpenseActions {
  const ExpenseActions(this._repository, this._onChanged);

  final ExpenseWriter _repository;
  final void Function() _onChanged;

  Future<void> save(ExpenseWriteRequest request, {String? expenseId}) async {
    if (expenseId == null) {
      await _repository.create(request);
    } else {
      await _repository.update(expenseId: expenseId, request: request);
    }
    _onChanged();
  }

  Future<void> delete(String expenseId) async {
    await _repository.delete(expenseId);
    _onChanged();
  }
}
