class ExpenseAnalysisCurrency {
  const ExpenseAnalysisCurrency({
    required this.currency,
    required this.totalAmount,
    required this.categories,
  });

  final String currency;
  final String totalAmount;
  final List<ExpenseAnalysisCategory> categories;
}

class ExpenseAnalysisCategory {
  const ExpenseAnalysisCategory({
    this.name,
    required this.amount,
    required this.ratio,
    required this.percentage,
  });

  final String? name;
  final String amount;
  final double ratio;
  final int percentage;
}
