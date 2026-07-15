import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';

CategoryBudgetSnapshot budgetFixture(List<ExpenseCategory> categories) {
  final totals = <(CategoryBudgetPeriod, String), CategoryBudgetTotal>{};
  for (final category in categories) {
    final key = (category.budgetPeriod, category.currency.code);
    totals[key] = CategoryBudgetTotal(
      period: category.budgetPeriod,
      currency: category.currency,
      amount: (totals[key]?.amount ?? 0) + category.limit.amount,
    );
  }
  final ordered = totals.values.toList()
    ..sort((a, b) => a.currency.code.compareTo(b.currency.code));
  return CategoryBudgetSnapshot(categories: categories, totals: ordered);
}

ExpenseCategory categoryFixture(String id, CategoryDraft draft) =>
    ExpenseCategory(
      id: id,
      name: draft.name,
      icon: draft.icon,
      currency: draft.currency,
      budgetPeriod: draft.budgetPeriod,
      limit: CategoryLimit(
        amount: draft.limit,
        balance: draft.limit,
        isExceeded: false,
      ),
      recipientPatterns: draft.recipientPatterns,
      matching: draft.matching,
    );
