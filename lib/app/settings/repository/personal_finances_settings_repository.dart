import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';

typedef ExpenseLookbackSettings = ({
  int assignmentLookbackDays,
  int initialCheckpointLookbackDays,
});

class PersonalFinancesSettingsRepository {
  PersonalFinancesSettingsRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getSettingsApi();

  final ApiTransport _transport;
  final SettingsApi _api;

  Future<ExpenseLookbackSettings> getExpenseLookbacks() =>
      _transport.run(() async {
        final response = await _api.getPersonalFinancesSettings(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('getPersonalFinancesSettings'),
        );
        final expenses = requireValue(response.data, 'settings').expenses;
        return (
          assignmentLookbackDays: expenses.categories.assignmentLookbackDays,
          initialCheckpointLookbackDays:
              expenses.sync_.initialCheckpointLookbackDays,
        );
      });
}
