import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/repository/income_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';

final incomeActionsProvider = Provider<IncomeActions>(
  (ref) => IncomeActions(
    ref.watch(incomeRepositoryProvider),
    () => ref.read(movementRevisionProvider.notifier).increment(),
  ),
);

class IncomeActions {
  const IncomeActions(this._repository, this._onChanged);

  final IncomeRepository _repository;
  final void Function() _onChanged;

  Future<void> save(IncomeWriteRequest request, {String? incomeId}) async {
    if (incomeId == null) {
      await _repository.create(request);
    } else {
      await _repository.update(incomeId: incomeId, request: request);
    }
    _onChanged();
  }

  Future<void> delete(String incomeId) async {
    await _repository.delete(incomeId);
    _onChanged();
  }
}
