// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_payment_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoanPaymentUpdateCWProxy {
  LoanPaymentUpdate amount(String? amount);

  LoanPaymentUpdate date(String? date);

  LoanPaymentUpdate comments(String? comments);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanPaymentUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanPaymentUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanPaymentUpdate call({String? amount, String? date, String? comments});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoanPaymentUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoanPaymentUpdate.copyWith.fieldName(...)`
class _$LoanPaymentUpdateCWProxyImpl implements _$LoanPaymentUpdateCWProxy {
  const _$LoanPaymentUpdateCWProxyImpl(this._value);

  final LoanPaymentUpdate _value;

  @override
  LoanPaymentUpdate amount(String? amount) => this(amount: amount);

  @override
  LoanPaymentUpdate date(String? date) => this(date: date);

  @override
  LoanPaymentUpdate comments(String? comments) => this(comments: comments);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanPaymentUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanPaymentUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanPaymentUpdate call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
  }) {
    return LoanPaymentUpdate(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String?,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as String?,
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String?,
    );
  }
}

extension $LoanPaymentUpdateCopyWith on LoanPaymentUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfLoanPaymentUpdate.copyWith(...)` or like so:`instanceOfLoanPaymentUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoanPaymentUpdateCWProxy get copyWith =>
      _$LoanPaymentUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanPaymentUpdate _$LoanPaymentUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoanPaymentUpdate', json, ($checkedConvert) {
      final val = LoanPaymentUpdate(
        amount: $checkedConvert('amount', (v) => v as String?),
        date: $checkedConvert('date', (v) => v as String?),
        comments: $checkedConvert('comments', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LoanPaymentUpdateToJson(LoanPaymentUpdate instance) =>
    <String, dynamic>{
      'amount': ?instance.amount,
      'date': ?instance.date,
      'comments': ?instance.comments,
    };
