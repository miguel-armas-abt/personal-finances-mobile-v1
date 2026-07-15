import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/model/bank_sync_preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/repository/bank_sync_preferences_repository.dart';

final bankSyncPreferencesRepositoryProvider = Provider(
  (ref) => BankSyncPreferencesRepository(ref.watch(transportProvider)),
);

final bankSyncPreferencesProvider =
    AsyncNotifierProvider.autoDispose<
      BankSyncPreferencesController,
      BankSyncPreferences
    >(BankSyncPreferencesController.new);

class BankSyncPreferencesController extends AsyncNotifier<BankSyncPreferences> {
  @override
  Future<BankSyncPreferences> build() =>
      ref.watch(bankSyncPreferencesRepositoryProvider).load();

  Future<BankSyncPreferences> save(Set<String> selection) async {
    final updated = await ref
        .read(bankSyncPreferencesRepositoryProvider)
        .save(selection);
    if (ref.mounted) state = AsyncData(updated);
    return updated;
  }
}
