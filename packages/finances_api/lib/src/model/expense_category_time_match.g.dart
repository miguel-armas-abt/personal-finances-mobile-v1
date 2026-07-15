// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_time_match.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryTimeMatchCWProxy {
  ExpenseCategoryTimeMatch operator_(String operator_);

  ExpenseCategoryTimeMatch value(String value);

  ExpenseCategoryTimeMatch upperValue(String? upperValue);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryTimeMatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryTimeMatch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryTimeMatch call({
    String operator_,
    String value,
    String? upperValue,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryTimeMatch.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryTimeMatch.copyWith.fieldName(...)`
class _$ExpenseCategoryTimeMatchCWProxyImpl
    implements _$ExpenseCategoryTimeMatchCWProxy {
  const _$ExpenseCategoryTimeMatchCWProxyImpl(this._value);

  final ExpenseCategoryTimeMatch _value;

  @override
  ExpenseCategoryTimeMatch operator_(String operator_) =>
      this(operator_: operator_);

  @override
  ExpenseCategoryTimeMatch value(String value) => this(value: value);

  @override
  ExpenseCategoryTimeMatch upperValue(String? upperValue) =>
      this(upperValue: upperValue);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryTimeMatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryTimeMatch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryTimeMatch call({
    Object? operator_ = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
    Object? upperValue = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryTimeMatch(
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

extension $ExpenseCategoryTimeMatchCopyWith on ExpenseCategoryTimeMatch {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryTimeMatch.copyWith(...)` or like so:`instanceOfExpenseCategoryTimeMatch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryTimeMatchCWProxy get copyWith =>
      _$ExpenseCategoryTimeMatchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryTimeMatch _$ExpenseCategoryTimeMatchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategoryTimeMatch', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['operator', 'value']);
  final val = ExpenseCategoryTimeMatch(
    operator_: $checkedConvert('operator', (v) => v as String),
    value: $checkedConvert('value', (v) => v as String),
    upperValue: $checkedConvert('upperValue', (v) => v as String?),
  );
  return val;
}, fieldKeyMap: const {'operator_': 'operator'});

Map<String, dynamic> _$ExpenseCategoryTimeMatchToJson(
  ExpenseCategoryTimeMatch instance,
) => <String, dynamic>{
  'operator': instance.operator_,
  'value': instance.value,
  'upperValue': ?instance.upperValue,
};
