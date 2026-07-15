import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/period_expenses_controller.dart';

final categoriesControllerProvider =
    AsyncNotifierProvider.autoDispose<
      CategoriesController,
      List<ExpenseCategory>
    >(CategoriesController.new);

class CategoriesController extends AsyncNotifier<List<ExpenseCategory>> {
  CategoryRepository get _repository => ref.read(categoryRepositoryProvider);

  @override
  Future<List<ExpenseCategory>> build() {
    return _repository.findAll();
  }

  Future<void> createCategory(ExpenseCategory category) async {
    final saved = await _repository.create(category);
    _changeCategories((categories) => [...categories, saved]);
  }

  Future<void> updateCategory(
    String categoryId,
    ExpenseCategory category, {
    bool updateExistingExpenses = false,
  }) async {
    final saved = await _repository.update(
      categoryId,
      category,
      updateExistingExpenses: updateExistingExpenses,
    );
    if (ref.mounted && updateExistingExpenses) {
      ref.read(expenseDataRevisionProvider.notifier).increment();
    }
    _changeCategories(
      (categories) => [
        for (final current in categories)
          if (current.id == categoryId) saved else current,
      ],
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    await _repository.delete(categoryId);
    _changeCategories(
      (categories) => [
        for (final category in categories)
          if (category.id != categoryId) category,
      ],
    );
  }

  void _changeCategories(
    List<ExpenseCategory> Function(List<ExpenseCategory>) change,
  ) {
    if (!ref.mounted) return;
    final categories = state.value;
    if (categories == null) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData(List.unmodifiable(change(categories)));
  }

  Future<int> assignExisting({
    required bool overwriteExistingCategories,
  }) async {
    try {
      final updated = await _repository.assignExisting(
        overwriteExistingCategories: overwriteExistingCategories,
      );
      if (ref.mounted) {
        ref.read(expenseDataRevisionProvider.notifier).increment();
        ref.invalidateSelf();
      }
      return updated;
    } on AppFailure {
      rethrow;
    }
  }
}
