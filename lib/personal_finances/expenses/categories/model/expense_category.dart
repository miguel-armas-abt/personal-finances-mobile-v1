import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

String normalizeCategoryName(String value) => value.trim().toUpperCase();

enum RecipientPatternCode {
  contains('CONTAINS'),
  notContains('NOT_CONTAINS');

  const RecipientPatternCode(this.code);

  factory RecipientPatternCode.fromCode(String code) {
    return RecipientPatternCode.values.firstWhere(
      (value) => value.code == code,
      orElse: () =>
          throw const FormatException('Unsupported recipient pattern'),
    );
  }

  final String code;
}

class RecipientPattern {
  const RecipientPattern({required this.code, required this.value});

  final RecipientPatternCode code;
  final String value;
}

enum CategoryBudgetPeriod { monthly, annual }

enum CategoryIconColor { red, orange, yellow, green, teal, blue, purple, pink }

class CategoryIcon {
  const CategoryIcon({this.name, this.color});

  final String? name;
  final CategoryIconColor? color;

  @override
  bool operator ==(Object other) =>
      other is CategoryIcon && name == other.name && color == other.color;

  @override
  int get hashCode => Object.hash(name, color);
}

class CategoryBudgetWindow {
  const CategoryBudgetWindow(this.start, this.endExclusive);

  final DateTime start;
  final DateTime endExclusive;
}

class CategoryLimit {
  const CategoryLimit({
    required this.amount,
    required this.isExceeded,
    required this.balance,
    this.usageRatio = 0,
  });

  final int amount;
  final bool isExceeded;
  final int balance;
  final double usageRatio;
}

class ExpenseCategory {
  const ExpenseCategory({
    required this.name,
    required this.currency,
    required this.limit,
    required this.recipientPatterns,
    this.matching,
    this.budgetPeriod = CategoryBudgetPeriod.monthly,
    this.budgetWindow,
    this.icon = const CategoryIcon(),
    this.id,
  });

  final String? id;
  final String name;
  final CategoryIcon icon;
  final CurrencyCode currency;
  final CategoryBudgetPeriod budgetPeriod;
  final CategoryBudgetWindow? budgetWindow;
  final CategoryLimit limit;
  final List<RecipientPattern> recipientPatterns;
  final CategoryMatching? matching;
}

class CategoryDraft {
  const CategoryDraft({
    required this.name,
    required this.currency,
    required this.budgetPeriod,
    required this.limit,
    required this.recipientPatterns,
    this.icon = const CategoryIcon(),
    this.matching,
  });

  final String name;
  final CurrencyCode currency;
  final CategoryBudgetPeriod budgetPeriod;
  final int limit;
  final List<RecipientPattern> recipientPatterns;
  final CategoryIcon icon;
  final CategoryMatching? matching;
}

class CategoryBudgetTotal {
  const CategoryBudgetTotal({
    required this.period,
    required this.currency,
    required this.amount,
  });

  final CategoryBudgetPeriod period;
  final CurrencyCode currency;
  final int amount;
}

class CategoryBudgetSnapshot {
  const CategoryBudgetSnapshot({
    required this.categories,
    required this.totals,
  });

  final List<ExpenseCategory> categories;
  final List<CategoryBudgetTotal> totals;
}

enum AmountMatchOperator {
  greaterThan('GREATER_THAN'),
  lessThan('LESS_THAN'),
  equal('EQUAL'),
  between('BETWEEN');

  const AmountMatchOperator(this.code);
  final String code;

  static AmountMatchOperator fromCode(String code) => values.firstWhere(
    (value) => value.code == code,
    orElse: () => throw const FormatException('Unsupported amount operator'),
  );
}

enum TimeMatchOperator {
  after('AFTER'),
  before('BEFORE'),
  between('BETWEEN');

  const TimeMatchOperator(this.code);
  final String code;

  static TimeMatchOperator fromCode(String code) => values.firstWhere(
    (value) => value.code == code,
    orElse: () => throw const FormatException('Unsupported time operator'),
  );
}

class CategoryAmountCondition {
  const CategoryAmountCondition({
    required this.operator,
    required this.value,
    this.upperValue,
  });
  final AmountMatchOperator operator;
  final int value;
  final int? upperValue;
}

class CategoryTimeCondition {
  const CategoryTimeCondition({
    required this.operator,
    required this.value,
    this.upperValue,
  });
  final TimeMatchOperator operator;
  final int value;
  final int? upperValue;
}

class CategoryMatching {
  const CategoryMatching({this.amount, this.time, this.days = const {}});
  final CategoryAmountCondition? amount;
  final CategoryTimeCondition? time;
  final Set<int> days;

  bool get isEmpty => amount == null && time == null && days.isEmpty;
}
