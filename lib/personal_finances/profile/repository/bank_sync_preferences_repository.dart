import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/mapper/bank_sync_preferences_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/model/bank_sync_preferences.dart';

class BankSyncPreferencesRepository {
  BankSyncPreferencesRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getSettingsApi();

  final ApiTransport _transport;
  final SettingsApi _api;

  Future<BankSyncPreferences> load() => _transport.run(() async {
    final response = await _api.getSyncBanks(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('getSyncBanks'),
    );
    return mapBankSyncPreferences(requireValue(response.data, 'sync banks'));
  });

  Future<BankSyncPreferences> save(Set<String> selection) => _transport.run(
    () async {
      final response = await _api.updateSyncBanks(
        authorization: await _transport.authorization(),
        callerName: _transport.callerName,
        traceParent: _transport.trace(),
        syncBankSelection: SyncBankSelection(selectedBankCodes: selection),
        extra: _transport.operation('updateSyncBanks'),
      );
      return mapBankSyncPreferences(requireValue(response.data, 'sync banks'));
    },
  );
}
