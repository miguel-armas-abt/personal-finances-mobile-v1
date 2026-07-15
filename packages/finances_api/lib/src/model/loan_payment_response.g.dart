// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_payment_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoanPaymentResponseCWProxy {
  LoanPaymentResponse transactionId(String transactionId);

  LoanPaymentResponse amount(String amount);

  LoanPaymentResponse date(String date);

  LoanPaymentResponse amountAndDateEditable(bool? amountAndDateEditable);

  LoanPaymentResponse comments(String? comments);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanPaymentResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanPaymentResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanPaymentResponse call({
    String transactionId,
    String amount,
    String date,
    bool? amountAndDateEditable,
    String? comments,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoanPaymentResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoanPaymentResponse.copyWith.fieldName(...)`
class _$LoanPaymentResponseCWProxyImpl implements _$LoanPaymentResponseCWProxy {
  const _$LoanPaymentResponseCWProxyImpl(this._value);

  final LoanPaymentResponse _value;

  @override
  LoanPaymentResponse transactionId(String transactionId) =>
      this(transactionId: transactionId);

  @override
  LoanPaymentResponse amount(String amount) => this(amount: amount);

  @override
  LoanPaymentResponse date(String date) => this(date: date);

  @override
  LoanPaymentResponse amountAndDateEditable(bool? amountAndDateEditable) =>
      this(amountAndDateEditable: amountAndDateEditable);

  @override
  LoanPaymentResponse comments(String? comments) => this(comments: comments);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanPaymentResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanPaymentResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanPaymentResponse call({
    Object? transactionId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? amountAndDateEditable = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
  }) {
    return LoanPaymentResponse(
      transactionId: transactionId == const $CopyWithPlaceholder()
          ? _value.transactionId
          // ignore: cast_nullable_to_non_nullable
          : transactionId as String,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as String,
      amountAndDateEditable:
          amountAndDateEditable == const $CopyWithPlaceholder()
          ? _value.amountAndDateEditable
          // ignore: cast_nullable_to_non_nullable
          : amountAndDateEditable as bool?,
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String?,
    );
  }
}

extension $LoanPaymentResponseCopyWith on LoanPaymentResponse {
  /// Returns a callable class that can be used as follows: `instanceOfLoanPaymentResponse.copyWith(...)` or like so:`instanceOfLoanPaymentResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoanPaymentResponseCWProxy get copyWith =>
      _$LoanPaymentResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanPaymentResponse _$LoanPaymentResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoanPaymentResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['transactionId', 'amount', 'date']);
      final val = LoanPaymentResponse(
        transactionId: $checkedConvert('transactionId', (v) => v as String),
        amount: $checkedConvert('amount', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        amountAndDateEditable: $checkedConvert(
          'amountAndDateEditable',
          (v) => v as bool?,
        ),
        comments: $checkedConvert('comments', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LoanPaymentResponseToJson(
  LoanPaymentResponse instance,
) => <String, dynamic>{
  'transactionId': instance.transactionId,
  'amount': instance.amount,
  'date': instance.date,
  'amountAndDateEditable': ?instance.amountAndDateEditable,
  'comments': ?instance.comments,
};
