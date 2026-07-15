import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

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

class CategoryLimit {
  const CategoryLimit({
    required this.amount,
    required this.isExceeded,
    required this.balance,
  });

  final int amount;
  final bool isExceeded;
  final int balance;
}

class ExpenseCategory {
  const ExpenseCategory({
    required this.name,
    required this.currency,
    required this.limit,
    required this.recipientPatterns,
    this.matching,
    this.icon,
    this.id,
  });

  final String? id;
  final String name;
  final String? icon;
  final CurrencyCode currency;
  final CategoryLimit limit;
  final List<RecipientPattern> recipientPatterns;
  final CategoryMatching? matching;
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
