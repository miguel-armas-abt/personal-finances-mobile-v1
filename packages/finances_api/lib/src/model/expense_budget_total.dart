//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_category_currency.dart';
import 'package:finances_api/src/model/expense_category_budget_period.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_budget_total.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseBudgetTotal {
  /// Returns a new [ExpenseBudgetTotal] instance.
  ExpenseBudgetTotal({
    required this.budgetPeriod,

    required this.currency,

    required this.amount,
  });

  @JsonKey(name: r'budgetPeriod', required: true, includeIfNull: false)
  final ExpenseCategoryBudgetPeriod budgetPeriod;

  @JsonKey(name: r'currency', required: true, includeIfNull: false)
  final ExpenseCategoryCurrency currency;

  /// Monto decimal.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final String amount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseBudgetTotal &&
          other.budgetPeriod == budgetPeriod &&
          other.currency == currency &&
          other.amount == amount;

  @override
  int get hashCode =>
      budgetPeriod.hashCode + currency.hashCode + amount.hashCode;

  factory ExpenseBudgetTotal.fromJson(Map<String, dynamic> json) =>
      _$ExpenseBudgetTotalFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseBudgetTotalToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
