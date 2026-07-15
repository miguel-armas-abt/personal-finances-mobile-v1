// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_match.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryMatchCWProxy {
  ExpenseCategoryMatch amount(ExpenseCategoryAmountMatch? amount);

  ExpenseCategoryMatch time(ExpenseCategoryTimeMatch? time);

  ExpenseCategoryMatch days(Set<String>? days);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryMatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryMatch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryMatch call({
    ExpenseCategoryAmountMatch? amount,
    ExpenseCategoryTimeMatch? time,
    Set<String>? days,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryMatch.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryMatch.copyWith.fieldName(...)`
class _$ExpenseCategoryMatchCWProxyImpl
    implements _$ExpenseCategoryMatchCWProxy {
  const _$ExpenseCategoryMatchCWProxyImpl(this._value);

  final ExpenseCategoryMatch _value;

  @override
  ExpenseCategoryMatch amount(ExpenseCategoryAmountMatch? amount) =>
      this(amount: amount);

  @override
  ExpenseCategoryMatch time(ExpenseCategoryTimeMatch? time) => this(time: time);

  @override
  ExpenseCategoryMatch days(Set<String>? days) => this(days: days);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryMatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryMatch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryMatch call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? time = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryMatch(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as ExpenseCategoryAmountMatch?,
      time: time == const $CopyWithPlaceholder()
          ? _value.time
          // ignore: cast_nullable_to_non_nullable
          : time as ExpenseCategoryTimeMatch?,
      days: days == const $CopyWithPlaceholder()
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as Set<String>?,
    );
  }
}

extension $ExpenseCategoryMatchCopyWith on ExpenseCategoryMatch {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryMatch.copyWith(...)` or like so:`instanceOfExpenseCategoryMatch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryMatchCWProxy get copyWith =>
      _$ExpenseCategoryMatchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryMatch _$ExpenseCategoryMatchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategoryMatch', json, ($checkedConvert) {
  final val = ExpenseCategoryMatch(
    amount: $checkedConvert(
      'amount',
      (v) => v == null
          ? null
          : ExpenseCategoryAmountMatch.fromJson(v as Map<String, dynamic>),
    ),
    time: $checkedConvert(
      'time',
      (v) => v == null
          ? null
          : ExpenseCategoryTimeMatch.fromJson(v as Map<String, dynamic>),
    ),
    days: $checkedConvert(
      'days',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ExpenseCategoryMatchToJson(
  ExpenseCategoryMatch instance,
) => <String, dynamic>{
  'amount': ?instance.amount?.toJson(),
  'time': ?instance.time?.toJson(),
  'days': ?instance.days?.toList(),
};
