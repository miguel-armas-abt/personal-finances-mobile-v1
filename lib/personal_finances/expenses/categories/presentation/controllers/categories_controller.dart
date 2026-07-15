import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';

final categoryBudgetClockProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

final categoriesControllerProvider =
    AsyncNotifierProvider.autoDispose<
      CategoriesController,
      CategoryBudgetSnapshot
    >(CategoriesController.new);

class CategoriesController extends AsyncNotifier<CategoryBudgetSnapshot> {
  CategoryRepository get _repository => ref.read(categoryRepositoryProvider);

  Timer? _rolloverTimer;

  @override
  Future<CategoryBudgetSnapshot> build() async {
    ref.watch(movementRevisionProvider);
    final clock = ref.watch(categoryBudgetClockProvider);
    final zone = ref.watch(expenseTimeZoneProvider);
    var active = true;
    ref.onDispose(() {
      active = false;
      _rolloverTimer?.cancel();
    });

    final snapshot = await _repository.loadBudget();
    if (active) _scheduleRollover(snapshot.categories, clock(), zone);
    return snapshot;
  }

  void refreshExpiredBudgets() {
    if (state.isLoading) return;
    final now = ref.read(categoryBudgetClockProvider)();
    final categories = state.value?.categories;
    final zone = ref.read(expenseTimeZoneProvider);
    if (categories != null &&
        categories.any((category) {
          final window = category.budgetWindow;
          return window != null &&
              !zone.instantFromWallTime(window.endExclusive).isAfter(now);
        })) {
      ref.invalidateSelf();
    }
  }

  void _scheduleRollover(
    List<ExpenseCategory> categories,
    DateTime now,
    ExpenseTimeZone zone,
  ) {
    _rolloverTimer?.cancel();
    DateTime? nextExpiry;
    for (final category in categories) {
      final window = category.budgetWindow;
      if (window == null) continue;
      final expiry = zone.instantFromWallTime(window.endExclusive);
      if (expiry.isAfter(now) &&
          (nextExpiry == null || expiry.isBefore(nextExpiry))) {
        nextExpiry = expiry;
      }
    }
    if (nextExpiry != null) {
      _rolloverTimer = Timer(nextExpiry.difference(now), ref.invalidateSelf);
    }
  }

  Future<void> createCategory(CategoryDraft category) async {
    await _repository.create(category);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> updateCategory(String categoryId, CategoryDraft category) async {
    await _repository.update(
      categoryId,
      category,
      updateExistingExpenses: true,
    );
    if (ref.mounted) ref.read(movementRevisionProvider.notifier).increment();
  }

  Future<void> deleteCategory(String categoryId) async {
    await _repository.delete(categoryId);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<int> assignExisting() async {
    final updated = await _repository.assignExisting(
      overwriteExistingCategories: true,
    );
    if (ref.mounted) ref.read(movementRevisionProvider.notifier).increment();
    return updated;
  }
}
