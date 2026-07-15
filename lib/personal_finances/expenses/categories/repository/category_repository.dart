import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';

abstract interface class CategoryRepository {
  Future<CategoryBudgetSnapshot> loadBudget();

  Future<ExpenseCategory> create(CategoryDraft category);

  Future<ExpenseCategory> update(
    String categoryId,
    CategoryDraft category, {
    required bool updateExistingExpenses,
  });

  Future<void> delete(String categoryId);

  Future<int> assignExisting({required bool overwriteExistingCategories});
}
