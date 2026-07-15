// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoanUpdateCWProxy {
  LoanUpdate dueDate(String dueDate);

  LoanUpdate interest(String interest);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanUpdate call({String dueDate, String interest});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoanUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoanUpdate.copyWith.fieldName(...)`
class _$LoanUpdateCWProxyImpl implements _$LoanUpdateCWProxy {
  const _$LoanUpdateCWProxyImpl(this._value);

  final LoanUpdate _value;

  @override
  LoanUpdate dueDate(String dueDate) => this(dueDate: dueDate);

  @override
  LoanUpdate interest(String interest) => this(interest: interest);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanUpdate call({
    Object? dueDate = const $CopyWithPlaceholder(),
    Object? interest = const $CopyWithPlaceholder(),
  }) {
    return LoanUpdate(
      dueDate: dueDate == const $CopyWithPlaceholder()
          ? _value.dueDate
          // ignore: cast_nullable_to_non_nullable
          : dueDate as String,
      interest: interest == const $CopyWithPlaceholder()
          ? _value.interest
          // ignore: cast_nullable_to_non_nullable
          : interest as String,
    );
  }
}

extension $LoanUpdateCopyWith on LoanUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfLoanUpdate.copyWith(...)` or like so:`instanceOfLoanUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoanUpdateCWProxy get copyWith => _$LoanUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanUpdate _$LoanUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoanUpdate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['dueDate', 'interest']);
      final val = LoanUpdate(
        dueDate: $checkedConvert('dueDate', (v) => v as String),
        interest: $checkedConvert('interest', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LoanUpdateToJson(LoanUpdate instance) =>
    <String, dynamic>{
      'dueDate': instance.dueDate,
      'interest': instance.interest,
    };
