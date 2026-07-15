import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/model/bank_sync_preferences.dart';

BankSyncPreferences mapBankSyncPreferences(SyncBankSettings settings) =>
    BankSyncPreferences(
      banks: settings.banks.map((bank) => (code: bank.code, name: bank.name)),
      selectedCodes: settings.selectedBankCodes,
    );
