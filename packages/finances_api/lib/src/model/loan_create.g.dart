// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoanCreateCWProxy {
  LoanCreate direction(LoanDirection direction);

  LoanCreate counterparty(String counterparty);

  LoanCreate currency(String currency);

  LoanCreate principal(String principal);

  LoanCreate interest(String? interest);

  LoanCreate dueDate(String dueDate);

  LoanCreate date(String date);

  LoanCreate comments(String? comments);

  LoanCreate transactionId(String? transactionId);

  LoanCreate requestId(String? requestId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanCreate call({
    LoanDirection direction,
    String counterparty,
    String currency,
    String principal,
    String? interest,
    String dueDate,
    String date,
    String? comments,
    String? transactionId,
    String? requestId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoanCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoanCreate.copyWith.fieldName(...)`
class _$LoanCreateCWProxyImpl implements _$LoanCreateCWProxy {
  const _$LoanCreateCWProxyImpl(this._value);

  final LoanCreate _value;

  @override
  LoanCreate direction(LoanDirection direction) => this(direction: direction);

  @override
  LoanCreate counterparty(String counterparty) =>
      this(counterparty: counterparty);

  @override
  LoanCreate currency(String currency) => this(currency: currency);

  @override
  LoanCreate principal(String principal) => this(principal: principal);

  @override
  LoanCreate interest(String? interest) => this(interest: interest);

  @override
  LoanCreate dueDate(String dueDate) => this(dueDate: dueDate);

  @override
  LoanCreate date(String date) => this(date: date);

  @override
  LoanCreate comments(String? comments) => this(comments: comments);

  @override
  LoanCreate transactionId(String? transactionId) =>
      this(transactionId: transactionId);

  @override
  LoanCreate requestId(String? requestId) => this(requestId: requestId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanCreate call({
    Object? direction = const $CopyWithPlaceholder(),
    Object? counterparty = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? principal = const $CopyWithPlaceholder(),
    Object? interest = const $CopyWithPlaceholder(),
    Object? dueDate = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
    Object? transactionId = const $CopyWithPlaceholder(),
    Object? requestId = const $CopyWithPlaceholder(),
  }) {
    return LoanCreate(
      direction: direction == const $CopyWithPlaceholder()
          ? _value.direction
          // ignore: cast_nullable_to_non_nullable
          : direction as LoanDirection,
      counterparty: counterparty == const $CopyWithPlaceholder()
          ? _value.counterparty
          // ignore: cast_nullable_to_non_nullable
          : counterparty as String,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String,
      principal: principal == const $CopyWithPlaceholder()
          ? _value.principal
          // ignore: cast_nullable_to_non_nullable
          : principal as String,
      interest: interest == const $CopyWithPlaceholder()
          ? _value.interest
          // ignore: cast_nullable_to_non_nullable
          : interest as String?,
      dueDate: dueDate == const $CopyWithPlaceholder()
          ? _value.dueDate
          // ignore: cast_nullable_to_non_nullable
          : dueDate as String,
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

extension $LoanCreateCopyWith on LoanCreate {
  /// Returns a callable class that can be used as follows: `instanceOfLoanCreate.copyWith(...)` or like so:`instanceOfLoanCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoanCreateCWProxy get copyWith => _$LoanCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanCreate _$LoanCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoanCreate', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'direction',
          'counterparty',
          'currency',
          'principal',
          'dueDate',
          'date',
        ],
      );
      final val = LoanCreate(
        direction: $checkedConvert(
          'direction',
          (v) => $enumDecode(_$LoanDirectionEnumMap, v),
        ),
        counterparty: $checkedConvert('counterparty', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String),
        principal: $checkedConvert('principal', (v) => v as String),
        interest: $checkedConvert('interest', (v) => v as String?),
        dueDate: $checkedConvert('dueDate', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        comments: $checkedConvert('comments', (v) => v as String?),
        transactionId: $checkedConvert('transactionId', (v) => v as String?),
        requestId: $checkedConvert('requestId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LoanCreateToJson(LoanCreate instance) =>
    <String, dynamic>{
      'direction': _$LoanDirectionEnumMap[instance.direction]!,
      'counterparty': instance.counterparty,
      'currency': instance.currency,
      'principal': instance.principal,
      'interest': ?instance.interest,
      'dueDate': instance.dueDate,
      'date': instance.date,
      'comments': ?instance.comments,
      'transactionId': ?instance.transactionId,
      'requestId': ?instance.requestId,
    };

const _$LoanDirectionEnumMap = {
  LoanDirection.RECEIVABLE: 'RECEIVABLE',
  LoanDirection.PAYABLE: 'PAYABLE',
};
