import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    ref.watch(expenseDataRevisionProvider);
    return _repository.findAll();
  }

  Future<void> createCategory(ExpenseCategory category) async {
    final saved = await _repository.create(category);
    _changeCategories((categories) => [...categories, saved]);
  }

  Future<void> updateCategory(
    String categoryId,
    ExpenseCategory category,
  ) async {
    final saved = await _repository.update(
      categoryId,
      category,
      updateExistingExpenses: true,
    );
    _changeCategories(
      (categories) => [
        for (final current in categories)
          if (current.id == categoryId) saved else current,
      ],
    );
    if (ref.mounted) ref.read(expenseDataRevisionProvider.notifier).increment();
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

  Future<int> assignExisting() async {
    final updated = await _repository.assignExisting(
      overwriteExistingCategories: true,
    );
    if (ref.mounted) ref.read(expenseDataRevisionProvider.notifier).increment();
    return updated;
  }
}
