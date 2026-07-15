import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/gmail_movement_importer.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/repository/income_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/repository/income_repository_impl.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/service/movement_sync_service.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/app/settings/repository/personal_finances_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/persistence/secure_token_storage.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository_impl.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/google_identity_data_source.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_analysis_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_write_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository_impl.dart';

final transportProvider = Provider<ApiTransport>((ref) {
  final transport = ApiTransport(
    ref.watch(appConfigProvider),
    ref.watch(tokenStorageProvider),
  );
  transport.dio.options.headers['Accept-Language'] = ref
      .read(initialPreferencesProvider)
      .language;
  ref.onDispose(() => transport.dio.close(force: true));
  return transport;
});

final personalSettingsRepositoryProvider =
    Provider<PersonalFinancesSettingsRepository>(
      (ref) => PersonalFinancesSettingsRepository(ref.watch(transportProvider)),
    );

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(transportProvider),
    GoogleIdentityDataSource(ref.watch(appConfigProvider)),
    ref.watch(tokenStorageProvider),
    ref.watch(personalSettingsRepositoryProvider),
  ),
);

final _movementRepositoryProvider = Provider<MovementRepository>(
  (ref) => MovementRepository(ref.watch(transportProvider)),
);

final movementReaderProvider = Provider<MovementReader>(
  (ref) => ref.watch(_movementRepositoryProvider),
);

final movementFilterReaderProvider = Provider<MovementFilterReader>(
  (ref) => ref.watch(_movementRepositoryProvider),
);

final gmailMovementImporterProvider = Provider<GmailMovementImporter>(
  (ref) => ref.watch(_movementRepositoryProvider),
);

final incomeRepositoryProvider = Provider<IncomeRepository>(
  (ref) => IncomeRepositoryImpl(ref.watch(transportProvider)),
);

final expenseAnalysisReaderProvider = Provider<ExpenseAnalysisReader>(
  (ref) => ExpenseAnalysisRepository(ref.watch(transportProvider)),
);

final expenseWriterProvider = Provider<ExpenseWriter>(
  (ref) => ExpenseWriteRepository(ref.watch(transportProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepositoryImpl(ref.watch(transportProvider)),
);

final expenseAssignmentLookbackDaysProvider = FutureProvider.autoDispose<int>(
  (ref) =>
      ref.watch(personalSettingsRepositoryProvider).getAssignmentLookbackDays(),
);

final movementSyncServiceProvider = Provider<MovementSyncService>(
  (ref) => MovementSyncService(
    ref.watch(authRepositoryProvider),
    ref.watch(gmailMovementImporterProvider),
  ),
);
