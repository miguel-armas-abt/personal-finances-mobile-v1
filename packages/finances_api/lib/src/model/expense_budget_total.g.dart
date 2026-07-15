// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_budget_total.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseBudgetTotalCWProxy {
  ExpenseBudgetTotal budgetPeriod(ExpenseCategoryBudgetPeriod budgetPeriod);

  ExpenseBudgetTotal currency(ExpenseCategoryCurrency currency);

  ExpenseBudgetTotal amount(String amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseBudgetTotal(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseBudgetTotal(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseBudgetTotal call({
    ExpenseCategoryBudgetPeriod budgetPeriod,
    ExpenseCategoryCurrency currency,
    String amount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseBudgetTotal.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseBudgetTotal.copyWith.fieldName(...)`
class _$ExpenseBudgetTotalCWProxyImpl implements _$ExpenseBudgetTotalCWProxy {
  const _$ExpenseBudgetTotalCWProxyImpl(this._value);

  final ExpenseBudgetTotal _value;

  @override
  ExpenseBudgetTotal budgetPeriod(ExpenseCategoryBudgetPeriod budgetPeriod) =>
      this(budgetPeriod: budgetPeriod);

  @override
  ExpenseBudgetTotal currency(ExpenseCategoryCurrency currency) =>
      this(currency: currency);

  @override
  ExpenseBudgetTotal amount(String amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseBudgetTotal(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseBudgetTotal(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseBudgetTotal call({
    Object? budgetPeriod = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return ExpenseBudgetTotal(
      budgetPeriod: budgetPeriod == const $CopyWithPlaceholder()
          ? _value.budgetPeriod
          // ignore: cast_nullable_to_non_nullable
          : budgetPeriod as ExpenseCategoryBudgetPeriod,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as ExpenseCategoryCurrency,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String,
    );
  }
}

extension $ExpenseBudgetTotalCopyWith on ExpenseBudgetTotal {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseBudgetTotal.copyWith(...)` or like so:`instanceOfExpenseBudgetTotal.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseBudgetTotalCWProxy get copyWith =>
      _$ExpenseBudgetTotalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseBudgetTotal _$ExpenseBudgetTotalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExpenseBudgetTotal', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['budgetPeriod', 'currency', 'amount'],
      );
      final val = ExpenseBudgetTotal(
        budgetPeriod: $checkedConvert(
          'budgetPeriod',
          (v) => $enumDecode(_$ExpenseCategoryBudgetPeriodEnumMap, v),
        ),
        currency: $checkedConvert(
          'currency',
          (v) => ExpenseCategoryCurrency.fromJson(v as Map<String, dynamic>),
        ),
        amount: $checkedConvert('amount', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ExpenseBudgetTotalToJson(
  ExpenseBudgetTotal instance,
) => <String, dynamic>{
  'budgetPeriod': _$ExpenseCategoryBudgetPeriodEnumMap[instance.budgetPeriod]!,
  'currency': instance.currency.toJson(),
  'amount': instance.amount,
};

const _$ExpenseCategoryBudgetPeriodEnumMap = {
  ExpenseCategoryBudgetPeriod.MONTHLY: 'MONTHLY',
  ExpenseCategoryBudgetPeriod.ANNUAL: 'ANNUAL',
};
