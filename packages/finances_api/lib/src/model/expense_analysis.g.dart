// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_analysis.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseAnalysisCWProxy {
  ExpenseAnalysis currencies(List<ExpenseAnalysisCurrency> currencies);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseAnalysis(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseAnalysis(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseAnalysis call({List<ExpenseAnalysisCurrency> currencies});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseAnalysis.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseAnalysis.copyWith.fieldName(...)`
class _$ExpenseAnalysisCWProxyImpl implements _$ExpenseAnalysisCWProxy {
  const _$ExpenseAnalysisCWProxyImpl(this._value);

  final ExpenseAnalysis _value;

  @override
  ExpenseAnalysis currencies(List<ExpenseAnalysisCurrency> currencies) =>
      this(currencies: currencies);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseAnalysis(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseAnalysis(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseAnalysis call({Object? currencies = const $CopyWithPlaceholder()}) {
    return ExpenseAnalysis(
      currencies: currencies == const $CopyWithPlaceholder()
          ? _value.currencies
          // ignore: cast_nullable_to_non_nullable
          : currencies as List<ExpenseAnalysisCurrency>,
    );
  }
}

extension $ExpenseAnalysisCopyWith on ExpenseAnalysis {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseAnalysis.copyWith(...)` or like so:`instanceOfExpenseAnalysis.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseAnalysisCWProxy get copyWith => _$ExpenseAnalysisCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseAnalysis _$ExpenseAnalysisFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExpenseAnalysis', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['currencies']);
      final val = ExpenseAnalysis(
        currencies: $checkedConvert(
          'currencies',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    ExpenseAnalysisCurrency.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ExpenseAnalysisToJson(ExpenseAnalysis instance) =>
    <String, dynamic>{
      'currencies': instance.currencies.map((e) => e.toJson()).toList(),
    };
