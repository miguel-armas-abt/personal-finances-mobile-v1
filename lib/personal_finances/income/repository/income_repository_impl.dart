import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/mapper/income_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/repository/income_repository.dart';

class IncomeRepositoryImpl implements IncomeRepository {
  IncomeRepositoryImpl(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getIncomeApi();

  final ApiTransport _transport;
  final IncomeApi _api;

  @override
  Future<String> create(IncomeWriteRequest request) => _transport.run(() async {
    final response = await _api.saveIncome(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('saveIncome'),
      incomeSaveRequest: toSaveIncome(request),
    );
    return requireValue(response.data?.incomeId, 'income ID');
  });

  @override
  Future<void> update({
    required String incomeId,
    required IncomeWriteRequest request,
  }) => _transport.run(() async {
    await _api.updateIncome(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('updateIncome'),
      incomeId: incomeId,
      incomeUpdateRequest: toUpdateIncome(request),
    );
  });

  @override
  Future<void> delete(String incomeId) => _transport.run(() async {
    await _api.deleteIncome(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('deleteIncome'),
      incomeId: incomeId,
    );
  });
}
