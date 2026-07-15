import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/period_expenses_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/model/expense_csv_file.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/repository/expense_csv_files.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/repository/expense_csv_repository.dart';

final expenseCsvRepositoryProvider = Provider<ExpenseCsvRepository>(
  (ref) => ExpenseCsvRepository(ref.watch(transportProvider)),
);

final expenseCsvFilesProvider = Provider<ExpenseCsvFiles>(
  (ref) => const ExpenseCsvFiles(),
);

final expenseCsvControllerProvider =
    NotifierProvider.autoDispose<ExpenseCsvController, bool>(
      ExpenseCsvController.new,
    );

class ExpenseCsvController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<ExpenseCsvFile?> chooseFile() =>
      _run<ExpenseCsvFile?>(ref.read(expenseCsvFilesProvider).choose);

  Future<bool?> export(
    ExpenseSearchCriteria criteria, {
    required bool Function() isActive,
  }) => _run(() async {
    final sessionId = _userId;
    final files = ref.read(expenseCsvFilesProvider);
    final file = await ref.read(expenseCsvRepositoryProvider).export(criteria);
    if (_userId != sessionId || !isActive()) throw const CancelledFailure();
    return files.save(file);
  });

  Future<bool?> import(ExpenseCsvFile file) => _run(() async {
    final sessionId = _userId;
    await ref.read(expenseCsvRepositoryProvider).import(file);
    if (_userId != sessionId) throw const CancelledFailure();
    ref.read(expenseDataRevisionProvider.notifier).increment();
    ref.invalidate(categoriesControllerProvider);
    return true;
  });

  String? get _userId =>
      ref.mounted ? ref.read(authControllerProvider).session?.user.id : null;

  Future<T?> _run<T>(Future<T> Function() action) async {
    if (state) return null;
    if (_userId == null) throw const UnauthorizedFailure();
    final link = ref.keepAlive();
    state = true;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = false;
      link.close();
    }
  }
}
