// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_amount_match.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryAmountMatchCWProxy {
  ExpenseCategoryAmountMatch operator_(String operator_);

  ExpenseCategoryAmountMatch value(String value);

  ExpenseCategoryAmountMatch upperValue(String? upperValue);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryAmountMatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryAmountMatch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryAmountMatch call({
    String operator_,
    String value,
    String? upperValue,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryAmountMatch.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryAmountMatch.copyWith.fieldName(...)`
class _$ExpenseCategoryAmountMatchCWProxyImpl
    implements _$ExpenseCategoryAmountMatchCWProxy {
  const _$ExpenseCategoryAmountMatchCWProxyImpl(this._value);

  final ExpenseCategoryAmountMatch _value;

  @override
  ExpenseCategoryAmountMatch operator_(String operator_) =>
      this(operator_: operator_);

  @override
  ExpenseCategoryAmountMatch value(String value) => this(value: value);

  @override
  ExpenseCategoryAmountMatch upperValue(String? upperValue) =>
      this(upperValue: upperValue);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryAmountMatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryAmountMatch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryAmountMatch call({
    Object? operator_ = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
    Object? upperValue = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryAmountMatch(
      operator_: operator_ == const $CopyWithPlaceholder()
          ? _value.operator_
          // ignore: cast_nullable_to_non_nullable
          : operator_ as String,
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as String,
      upperValue: upperValue == const $CopyWithPlaceholder()
          ? _value.upperValue
          // ignore: cast_nullable_to_non_nullable
          : upperValue as String?,
    );
  }
}

extension $ExpenseCategoryAmountMatchCopyWith on ExpenseCategoryAmountMatch {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryAmountMatch.copyWith(...)` or like so:`instanceOfExpenseCategoryAmountMatch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryAmountMatchCWProxy get copyWith =>
      _$ExpenseCategoryAmountMatchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryAmountMatch _$ExpenseCategoryAmountMatchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategoryAmountMatch', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['operator', 'value']);
  final val = ExpenseCategoryAmountMatch(
    operator_: $checkedConvert('operator', (v) => v as String),
    value: $checkedConvert('value', (v) => v as String),
    upperValue: $checkedConvert('upperValue', (v) => v as String?),
  );
  return val;
}, fieldKeyMap: const {'operator_': 'operator'});

Map<String, dynamic> _$ExpenseCategoryAmountMatchToJson(
  ExpenseCategoryAmountMatch instance,
) => <String, dynamic>{
  'operator': instance.operator_,
  'value': instance.value,
  'upperValue': ?instance.upperValue,
};
