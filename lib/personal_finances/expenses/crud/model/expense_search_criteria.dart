class ExpenseSearchCriteria {
  const ExpenseSearchCriteria({
    this.recipient,
    this.categoryId,
    this.currency,
    this.from,
    this.to,
    this.includeUndated = false,
  });

  final String? recipient;
  final String? categoryId;
  final String? currency;
  final DateTime? from;
  final DateTime? to;
  final bool includeUndated;

  bool get hasFilters {
    return recipient != null ||
        categoryId != null ||
        currency != null ||
        from != null ||
        to != null;
  }
}
