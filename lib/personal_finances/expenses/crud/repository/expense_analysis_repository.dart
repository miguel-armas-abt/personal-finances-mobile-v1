import 'package:finances_api/finances_api.dart' show FinancesApi, ExpenseApi;
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/backend_date_time_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/mapper/expense_analysis_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_analysis.dart';

abstract interface class ExpenseAnalysisReader {
  Future<List<ExpenseAnalysisCurrency>> read({
    required DateTime from,
    required DateTime to,
  });
}

class ExpenseAnalysisRepository implements ExpenseAnalysisReader {
  ExpenseAnalysisRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getExpenseApi();

  final ApiTransport _transport;
  final ExpenseApi _api;

  @override
  Future<List<ExpenseAnalysisCurrency>> read({
    required DateTime from,
    required DateTime to,
  }) => _transport.run(() async {
    final response = await _api.getExpenseAnalysis(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('getExpenseAnalysis'),
      from: formatBackendUtcDateTime(from),
      to: formatBackendUtcDateTime(to),
    );
    return mapExpenseAnalysis(requireValue(response.data, 'expense analysis'));
  });
}
