// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_response_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementResponseDtoCWProxy {
  MovementResponseDto direction(TransactionDirection? direction);

  MovementResponseDto incomeType(String? incomeType);

  MovementResponseDto incomeCadence(IncomeCadence? incomeCadence);

  MovementResponseDto loanId(String? loanId);

  MovementResponseDto loanMovement(LoanMovement? loanMovement);

  MovementResponseDto id(String? id);

  MovementResponseDto gmailMessageId(String? gmailMessageId);

  MovementResponseDto date(DateTime? date);

  MovementResponseDto detail(MovementResponseDetail? detail);

  MovementResponseDto currency(MovementResponseCurrency? currency);

  MovementResponseDto amount(String? amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseDto call({
    TransactionDirection? direction,
    String? incomeType,
    IncomeCadence? incomeCadence,
    String? loanId,
    LoanMovement? loanMovement,
    String? id,
    String? gmailMessageId,
    DateTime? date,
    MovementResponseDetail? detail,
    MovementResponseCurrency? currency,
    String? amount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementResponseDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementResponseDto.copyWith.fieldName(...)`
class _$MovementResponseDtoCWProxyImpl implements _$MovementResponseDtoCWProxy {
  const _$MovementResponseDtoCWProxyImpl(this._value);

  final MovementResponseDto _value;

  @override
  MovementResponseDto direction(TransactionDirection? direction) =>
      this(direction: direction);

  @override
  MovementResponseDto incomeType(String? incomeType) =>
      this(incomeType: incomeType);

  @override
  MovementResponseDto incomeCadence(IncomeCadence? incomeCadence) =>
      this(incomeCadence: incomeCadence);

  @override
  MovementResponseDto loanId(String? loanId) => this(loanId: loanId);

  @override
  MovementResponseDto loanMovement(LoanMovement? loanMovement) =>
      this(loanMovement: loanMovement);

  @override
  MovementResponseDto id(String? id) => this(id: id);

  @override
  MovementResponseDto gmailMessageId(String? gmailMessageId) =>
      this(gmailMessageId: gmailMessageId);

  @override
  MovementResponseDto date(DateTime? date) => this(date: date);

  @override
  MovementResponseDto detail(MovementResponseDetail? detail) =>
      this(detail: detail);

  @override
  MovementResponseDto currency(MovementResponseCurrency? currency) =>
      this(currency: currency);

  @override
  MovementResponseDto amount(String? amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseDto call({
    Object? direction = const $CopyWithPlaceholder(),
    Object? incomeType = const $CopyWithPlaceholder(),
    Object? incomeCadence = const $CopyWithPlaceholder(),
    Object? loanId = const $CopyWithPlaceholder(),
    Object? loanMovement = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? gmailMessageId = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return MovementResponseDto(
      direction: direction == const $CopyWithPlaceholder()
          ? _value.direction
          // ignore: cast_nullable_to_non_nullable
          : direction as TransactionDirection?,
      incomeType: incomeType == const $CopyWithPlaceholder()
          ? _value.incomeType
          // ignore: cast_nullable_to_non_nullable
          : incomeType as String?,
      incomeCadence: incomeCadence == const $CopyWithPlaceholder()
          ? _value.incomeCadence
          // ignore: cast_nullable_to_non_nullable
          : incomeCadence as IncomeCadence?,
      loanId: loanId == const $CopyWithPlaceholder()
          ? _value.loanId
          // ignore: cast_nullable_to_non_nullable
          : loanId as String?,
      loanMovement: loanMovement == const $CopyWithPlaceholder()
          ? _value.loanMovement
          // ignore: cast_nullable_to_non_nullable
          : loanMovement as LoanMovement?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String?,
      gmailMessageId: gmailMessageId == const $CopyWithPlaceholder()
          ? _value.gmailMessageId
          // ignore: cast_nullable_to_non_nullable
          : gmailMessageId as String?,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime?,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as MovementResponseDetail?,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as MovementResponseCurrency?,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String?,
    );
  }
}

extension $MovementResponseDtoCopyWith on MovementResponseDto {
  /// Returns a callable class that can be used as follows: `instanceOfMovementResponseDto.copyWith(...)` or like so:`instanceOfMovementResponseDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementResponseDtoCWProxy get copyWith =>
      _$MovementResponseDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementResponseDto _$MovementResponseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MovementResponseDto', json, ($checkedConvert) {
      final val = MovementResponseDto(
        direction: $checkedConvert(
          'direction',
          (v) => $enumDecodeNullable(_$TransactionDirectionEnumMap, v),
        ),
        incomeType: $checkedConvert('incomeType', (v) => v as String?),
        incomeCadence: $checkedConvert(
          'incomeCadence',
          (v) => $enumDecodeNullable(_$IncomeCadenceEnumMap, v),
        ),
        loanId: $checkedConvert('loanId', (v) => v as String?),
        loanMovement: $checkedConvert(
          'loanMovement',
          (v) => $enumDecodeNullable(_$LoanMovementEnumMap, v),
        ),
        id: $checkedConvert('id', (v) => v as String?),
        gmailMessageId: $checkedConvert('gmailMessageId', (v) => v as String?),
        date: $checkedConvert(
          'date',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        detail: $checkedConvert(
          'detail',
          (v) => v == null
              ? null
              : MovementResponseDetail.fromJson(v as Map<String, dynamic>),
        ),
        currency: $checkedConvert(
          'currency',
          (v) => v == null
              ? null
              : MovementResponseCurrency.fromJson(v as Map<String, dynamic>),
        ),
        amount: $checkedConvert('amount', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MovementResponseDtoToJson(
  MovementResponseDto instance,
) => <String, dynamic>{
  'direction': ?_$TransactionDirectionEnumMap[instance.direction],
  'incomeType': ?instance.incomeType,
  'incomeCadence': ?_$IncomeCadenceEnumMap[instance.incomeCadence],
  'loanId': ?instance.loanId,
  'loanMovement': ?_$LoanMovementEnumMap[instance.loanMovement],
  'id': ?instance.id,
  'gmailMessageId': ?instance.gmailMessageId,
  'date': ?instance.date?.toIso8601String(),
  'detail': ?instance.detail?.toJson(),
  'currency': ?instance.currency?.toJson(),
  'amount': ?instance.amount,
};

const _$TransactionDirectionEnumMap = {
  TransactionDirection.EXPENSE: 'EXPENSE',
  TransactionDirection.INCOME: 'INCOME',
};

const _$IncomeCadenceEnumMap = {
  IncomeCadence.ONE_TIME: 'ONE_TIME',
  IncomeCadence.WEEKLY: 'WEEKLY',
  IncomeCadence.FORTNIGHTLY: 'FORTNIGHTLY',
  IncomeCadence.MONTHLY: 'MONTHLY',
  IncomeCadence.ANNUAL: 'ANNUAL',
};

const _$LoanMovementEnumMap = {
  LoanMovement.PRINCIPAL: 'PRINCIPAL',
  LoanMovement.PAYMENT: 'PAYMENT',
};
