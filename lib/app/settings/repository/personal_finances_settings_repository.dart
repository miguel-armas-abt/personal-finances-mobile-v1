import 'package:personal_finances_mobile_v1/app/preferences/account_preferences.dart';
import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';

class PersonalFinancesSettingsRepository {
  PersonalFinancesSettingsRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getSettingsApi();

  final ApiTransport _transport;
  final SettingsApi _api;

  Future<AccountPreferences> getUserPreferences() => _transport.run(() async {
    final response = await _api.getUserPreferences(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('getUserPreferences'),
    );
    return _mapPreferences(requireValue(response.data, 'preferences'));
  });

  Future<AccountPreferences> updateUserPreferences({
    String? timeZone,
    String? currency,
    String? language,
  }) => _transport.run(() async {
    final response = await _api.updateUserPreferences(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('updateUserPreferences'),
      userPreferencesUpdate: UserPreferencesUpdate(
        timeZone: timeZone,
        currency: currency,
        language: language,
      ),
    );
    return _mapPreferences(requireValue(response.data, 'preferences'));
  });

  AccountPreferences _mapPreferences(UserPreferences value) =>
      AccountPreferences(
        timeZone: value.timeZone,
        currency: value.currency,
        language: value.language,
      );

  Future<int> getAssignmentLookbackDays() => _transport.run(() async {
    final response = await _api.getPersonalFinancesSettings(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('getPersonalFinancesSettings'),
    );
    return requireValue(
      response.data,
      'settings',
    ).expenses.categories.assignmentLookbackDays;
  });
}
