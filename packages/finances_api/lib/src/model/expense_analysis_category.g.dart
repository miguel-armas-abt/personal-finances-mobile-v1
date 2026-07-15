// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_analysis_category.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseAnalysisCategoryCWProxy {
  ExpenseAnalysisCategory categoryId(String? categoryId);

  ExpenseAnalysisCategory name(String? name);

  ExpenseAnalysisCategory amount(String amount);

  ExpenseAnalysisCategory ratio(double ratio);

  ExpenseAnalysisCategory percentage(int percentage);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseAnalysisCategory(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseAnalysisCategory(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseAnalysisCategory call({
    String? categoryId,
    String? name,
    String amount,
    double ratio,
    int percentage,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseAnalysisCategory.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseAnalysisCategory.copyWith.fieldName(...)`
class _$ExpenseAnalysisCategoryCWProxyImpl
    implements _$ExpenseAnalysisCategoryCWProxy {
  const _$ExpenseAnalysisCategoryCWProxyImpl(this._value);

  final ExpenseAnalysisCategory _value;

  @override
  ExpenseAnalysisCategory categoryId(String? categoryId) =>
      this(categoryId: categoryId);

  @override
  ExpenseAnalysisCategory name(String? name) => this(name: name);

  @override
  ExpenseAnalysisCategory amount(String amount) => this(amount: amount);

  @override
  ExpenseAnalysisCategory ratio(double ratio) => this(ratio: ratio);

  @override
  ExpenseAnalysisCategory percentage(int percentage) =>
      this(percentage: percentage);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseAnalysisCategory(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseAnalysisCategory(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseAnalysisCategory call({
    Object? categoryId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? ratio = const $CopyWithPlaceholder(),
    Object? percentage = const $CopyWithPlaceholder(),
  }) {
    return ExpenseAnalysisCategory(
      categoryId: categoryId == const $CopyWithPlaceholder()
          ? _value.categoryId
          // ignore: cast_nullable_to_non_nullable
          : categoryId as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String,
      ratio: ratio == const $CopyWithPlaceholder()
          ? _value.ratio
          // ignore: cast_nullable_to_non_nullable
          : ratio as double,
      percentage: percentage == const $CopyWithPlaceholder()
          ? _value.percentage
          // ignore: cast_nullable_to_non_nullable
          : percentage as int,
    );
  }
}

extension $ExpenseAnalysisCategoryCopyWith on ExpenseAnalysisCategory {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseAnalysisCategory.copyWith(...)` or like so:`instanceOfExpenseAnalysisCategory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseAnalysisCategoryCWProxy get copyWith =>
      _$ExpenseAnalysisCategoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseAnalysisCategory _$ExpenseAnalysisCategoryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseAnalysisCategory', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['amount', 'ratio', 'percentage']);
  final val = ExpenseAnalysisCategory(
    categoryId: $checkedConvert('categoryId', (v) => v as String?),
    name: $checkedConvert('name', (v) => v as String?),
    amount: $checkedConvert('amount', (v) => v as String),
    ratio: $checkedConvert('ratio', (v) => (v as num).toDouble()),
    percentage: $checkedConvert('percentage', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ExpenseAnalysisCategoryToJson(
  ExpenseAnalysisCategory instance,
) => <String, dynamic>{
  'categoryId': ?instance.categoryId,
  'name': ?instance.name,
  'amount': instance.amount,
  'ratio': instance.ratio,
  'percentage': instance.percentage,
};
