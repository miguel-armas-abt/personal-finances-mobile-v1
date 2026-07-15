// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_analysis_currency.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseAnalysisCurrencyCWProxy {
  ExpenseAnalysisCurrency currency(String currency);

  ExpenseAnalysisCurrency totalAmount(String totalAmount);

  ExpenseAnalysisCurrency categories(List<ExpenseAnalysisCategory> categories);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseAnalysisCurrency(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseAnalysisCurrency(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseAnalysisCurrency call({
    String currency,
    String totalAmount,
    List<ExpenseAnalysisCategory> categories,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseAnalysisCurrency.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseAnalysisCurrency.copyWith.fieldName(...)`
class _$ExpenseAnalysisCurrencyCWProxyImpl
    implements _$ExpenseAnalysisCurrencyCWProxy {
  const _$ExpenseAnalysisCurrencyCWProxyImpl(this._value);

  final ExpenseAnalysisCurrency _value;

  @override
  ExpenseAnalysisCurrency currency(String currency) => this(currency: currency);

  @override
  ExpenseAnalysisCurrency totalAmount(String totalAmount) =>
      this(totalAmount: totalAmount);

  @override
  ExpenseAnalysisCurrency categories(
    List<ExpenseAnalysisCategory> categories,
  ) => this(categories: categories);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseAnalysisCurrency(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseAnalysisCurrency(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseAnalysisCurrency call({
    Object? currency = const $CopyWithPlaceholder(),
    Object? totalAmount = const $CopyWithPlaceholder(),
    Object? categories = const $CopyWithPlaceholder(),
  }) {
    return ExpenseAnalysisCurrency(
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String,
      totalAmount: totalAmount == const $CopyWithPlaceholder()
          ? _value.totalAmount
          // ignore: cast_nullable_to_non_nullable
          : totalAmount as String,
      categories: categories == const $CopyWithPlaceholder()
          ? _value.categories
          // ignore: cast_nullable_to_non_nullable
          : categories as List<ExpenseAnalysisCategory>,
    );
  }
}

extension $ExpenseAnalysisCurrencyCopyWith on ExpenseAnalysisCurrency {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseAnalysisCurrency.copyWith(...)` or like so:`instanceOfExpenseAnalysisCurrency.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseAnalysisCurrencyCWProxy get copyWith =>
      _$ExpenseAnalysisCurrencyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseAnalysisCurrency _$ExpenseAnalysisCurrencyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseAnalysisCurrency', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['currency', 'totalAmount', 'categories'],
  );
  final val = ExpenseAnalysisCurrency(
    currency: $checkedConvert('currency', (v) => v as String),
    totalAmount: $checkedConvert('totalAmount', (v) => v as String),
    categories: $checkedConvert(
      'categories',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ExpenseAnalysisCategory.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ExpenseAnalysisCurrencyToJson(
  ExpenseAnalysisCurrency instance,
) => <String, dynamic>{
  'currency': instance.currency,
  'totalAmount': instance.totalAmount,
  'categories': instance.categories.map((e) => e.toJson()).toList(),
};
