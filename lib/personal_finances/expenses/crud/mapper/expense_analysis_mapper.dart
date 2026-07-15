import 'package:finances_api/finances_api.dart' as api;
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_analysis.dart';

List<ExpenseAnalysisCurrency> mapExpenseAnalysis(
  api.ExpenseAnalysis response,
) => List.unmodifiable(
  requireValue(response.currencies, 'analysis currencies').map(
    (entry) => ExpenseAnalysisCurrency(
      currency: requireValue(entry.currency, 'analysis currency'),
      totalAmount: requireValue(entry.totalAmount, 'analysis total'),
      categories: List.unmodifiable(
        requireValue(entry.categories, 'analysis categories').map(
          (category) => ExpenseAnalysisCategory(
            name: category.name,
            amount: requireValue(category.amount, 'category amount'),
            ratio: requireValue(category.ratio, 'category ratio').toDouble(),
            percentage: requireValue(
              category.percentage,
              'category percentage',
            ),
          ),
        ),
      ),
    ),
  ),
);
