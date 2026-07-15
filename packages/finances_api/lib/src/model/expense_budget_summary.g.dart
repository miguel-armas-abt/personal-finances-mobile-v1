// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_budget_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseBudgetSummaryCWProxy {
  ExpenseBudgetSummary categories(List<ExpenseCategoryResponse> categories);

  ExpenseBudgetSummary totals(List<ExpenseBudgetTotal> totals);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseBudgetSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseBudgetSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseBudgetSummary call({
    List<ExpenseCategoryResponse> categories,
    List<ExpenseBudgetTotal> totals,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseBudgetSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseBudgetSummary.copyWith.fieldName(...)`
class _$ExpenseBudgetSummaryCWProxyImpl
    implements _$ExpenseBudgetSummaryCWProxy {
  const _$ExpenseBudgetSummaryCWProxyImpl(this._value);

  final ExpenseBudgetSummary _value;

  @override
  ExpenseBudgetSummary categories(List<ExpenseCategoryResponse> categories) =>
      this(categories: categories);

  @override
  ExpenseBudgetSummary totals(List<ExpenseBudgetTotal> totals) =>
      this(totals: totals);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseBudgetSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseBudgetSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseBudgetSummary call({
    Object? categories = const $CopyWithPlaceholder(),
    Object? totals = const $CopyWithPlaceholder(),
  }) {
    return ExpenseBudgetSummary(
      categories: categories == const $CopyWithPlaceholder()
          ? _value.categories
          // ignore: cast_nullable_to_non_nullable
          : categories as List<ExpenseCategoryResponse>,
      totals: totals == const $CopyWithPlaceholder()
          ? _value.totals
          // ignore: cast_nullable_to_non_nullable
          : totals as List<ExpenseBudgetTotal>,
    );
  }
}

extension $ExpenseBudgetSummaryCopyWith on ExpenseBudgetSummary {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseBudgetSummary.copyWith(...)` or like so:`instanceOfExpenseBudgetSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseBudgetSummaryCWProxy get copyWith =>
      _$ExpenseBudgetSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseBudgetSummary _$ExpenseBudgetSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseBudgetSummary', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['categories', 'totals']);
  final val = ExpenseBudgetSummary(
    categories: $checkedConvert(
      'categories',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ExpenseCategoryResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    totals: $checkedConvert(
      'totals',
      (v) => (v as List<dynamic>)
          .map((e) => ExpenseBudgetTotal.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ExpenseBudgetSummaryToJson(
  ExpenseBudgetSummary instance,
) => <String, dynamic>{
  'categories': instance.categories.map((e) => e.toJson()).toList(),
  'totals': instance.totals.map((e) => e.toJson()).toList(),
};
