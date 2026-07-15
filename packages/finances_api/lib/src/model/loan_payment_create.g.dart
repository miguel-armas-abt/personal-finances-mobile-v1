// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_payment_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoanPaymentCreateCWProxy {
  LoanPaymentCreate amount(String amount);

  LoanPaymentCreate date(String date);

  LoanPaymentCreate comments(String? comments);

  LoanPaymentCreate transactionId(String? transactionId);

  LoanPaymentCreate requestId(String? requestId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanPaymentCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanPaymentCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanPaymentCreate call({
    String amount,
    String date,
    String? comments,
    String? transactionId,
    String? requestId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoanPaymentCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoanPaymentCreate.copyWith.fieldName(...)`
class _$LoanPaymentCreateCWProxyImpl implements _$LoanPaymentCreateCWProxy {
  const _$LoanPaymentCreateCWProxyImpl(this._value);

  final LoanPaymentCreate _value;

  @override
  LoanPaymentCreate amount(String amount) => this(amount: amount);

  @override
  LoanPaymentCreate date(String date) => this(date: date);

  @override
  LoanPaymentCreate comments(String? comments) => this(comments: comments);

  @override
  LoanPaymentCreate transactionId(String? transactionId) =>
      this(transactionId: transactionId);

  @override
  LoanPaymentCreate requestId(String? requestId) => this(requestId: requestId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanPaymentCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanPaymentCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanPaymentCreate call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
    Object? transactionId = const $CopyWithPlaceholder(),
    Object? requestId = const $CopyWithPlaceholder(),
  }) {
    return LoanPaymentCreate(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as String,
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String?,
      transactionId: transactionId == const $CopyWithPlaceholder()
          ? _value.transactionId
          // ignore: cast_nullable_to_non_nullable
          : transactionId as String?,
      requestId: requestId == const $CopyWithPlaceholder()
          ? _value.requestId
          // ignore: cast_nullable_to_non_nullable
          : requestId as String?,
    );
  }
}

extension $LoanPaymentCreateCopyWith on LoanPaymentCreate {
  /// Returns a callable class that can be used as follows: `instanceOfLoanPaymentCreate.copyWith(...)` or like so:`instanceOfLoanPaymentCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoanPaymentCreateCWProxy get copyWith =>
      _$LoanPaymentCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanPaymentCreate _$LoanPaymentCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoanPaymentCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'date']);
      final val = LoanPaymentCreate(
        amount: $checkedConvert('amount', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        comments: $checkedConvert('comments', (v) => v as String?),
        transactionId: $checkedConvert('transactionId', (v) => v as String?),
        requestId: $checkedConvert('requestId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LoanPaymentCreateToJson(LoanPaymentCreate instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'date': instance.date,
      'comments': ?instance.comments,
      'transactionId': ?instance.transactionId,
      'requestId': ?instance.requestId,
    };
