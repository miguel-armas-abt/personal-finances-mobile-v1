import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';

abstract interface class CategoryRepository {
  Future<List<ExpenseCategory>> findAll();

  Future<ExpenseCategory> create(ExpenseCategory category);

  Future<ExpenseCategory> update(
    String categoryId,
    ExpenseCategory category, {
    required bool updateExistingExpenses,
  });

  Future<void> delete(String categoryId);

  Future<int> assignExisting({required bool overwriteExistingCategories});
}
