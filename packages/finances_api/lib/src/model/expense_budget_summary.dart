//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_budget_total.dart';
import 'package:finances_api/src/model/expense_category_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_budget_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseBudgetSummary {
  /// Returns a new [ExpenseBudgetSummary] instance.
  ExpenseBudgetSummary({required this.categories, required this.totals});

  @JsonKey(name: r'categories', required: true, includeIfNull: false)
  final List<ExpenseCategoryResponse> categories;

  @JsonKey(name: r'totals', required: true, includeIfNull: false)
  final List<ExpenseBudgetTotal> totals;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseBudgetSummary &&
          other.categories == categories &&
          other.totals == totals;

  @override
  int get hashCode => categories.hashCode + totals.hashCode;

  factory ExpenseBudgetSummary.fromJson(Map<String, dynamic> json) =>
      _$ExpenseBudgetSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseBudgetSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
