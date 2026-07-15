// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_save_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IncomeSaveRequestCWProxy {
  IncomeSaveRequest incomeType(String? incomeType);

  IncomeSaveRequest incomeCadence(IncomeCadence? incomeCadence);

  IncomeSaveRequest date(String date);

  IncomeSaveRequest detail(IncomeSaveDetail detail);

  IncomeSaveRequest currency(String currency);

  IncomeSaveRequest amount(String amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeSaveRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeSaveRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeSaveRequest call({
    String? incomeType,
    IncomeCadence? incomeCadence,
    String date,
    IncomeSaveDetail detail,
    String currency,
    String amount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIncomeSaveRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIncomeSaveRequest.copyWith.fieldName(...)`
class _$IncomeSaveRequestCWProxyImpl implements _$IncomeSaveRequestCWProxy {
  const _$IncomeSaveRequestCWProxyImpl(this._value);

  final IncomeSaveRequest _value;

  @override
  IncomeSaveRequest incomeType(String? incomeType) =>
      this(incomeType: incomeType);

  @override
  IncomeSaveRequest incomeCadence(IncomeCadence? incomeCadence) =>
      this(incomeCadence: incomeCadence);

  @override
  IncomeSaveRequest date(String date) => this(date: date);

  @override
  IncomeSaveRequest detail(IncomeSaveDetail detail) => this(detail: detail);

  @override
  IncomeSaveRequest currency(String currency) => this(currency: currency);

  @override
  IncomeSaveRequest amount(String amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeSaveRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeSaveRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeSaveRequest call({
    Object? incomeType = const $CopyWithPlaceholder(),
    Object? incomeCadence = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return IncomeSaveRequest(
      incomeType: incomeType == const $CopyWithPlaceholder()
          ? _value.incomeType
          // ignore: cast_nullable_to_non_nullable
          : incomeType as String?,
      incomeCadence: incomeCadence == const $CopyWithPlaceholder()
          ? _value.incomeCadence
          // ignore: cast_nullable_to_non_nullable
          : incomeCadence as IncomeCadence?,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as String,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as IncomeSaveDetail,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as String,
    );
  }
}

extension $IncomeSaveRequestCopyWith on IncomeSaveRequest {
  /// Returns a callable class that can be used as follows: `instanceOfIncomeSaveRequest.copyWith(...)` or like so:`instanceOfIncomeSaveRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IncomeSaveRequestCWProxy get copyWith =>
      _$IncomeSaveRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IncomeSaveRequest _$IncomeSaveRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IncomeSaveRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['date', 'detail', 'currency', 'amount'],
      );
      final val = IncomeSaveRequest(
        incomeType: $checkedConvert('incomeType', (v) => v as String?),
        incomeCadence: $checkedConvert(
          'incomeCadence',
          (v) => $enumDecodeNullable(_$IncomeCadenceEnumMap, v),
        ),
        date: $checkedConvert('date', (v) => v as String),
        detail: $checkedConvert(
          'detail',
          (v) => IncomeSaveDetail.fromJson(v as Map<String, dynamic>),
        ),
        currency: $checkedConvert('currency', (v) => v as String),
        amount: $checkedConvert('amount', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$IncomeSaveRequestToJson(IncomeSaveRequest instance) =>
    <String, dynamic>{
      'incomeType': ?instance.incomeType,
      'incomeCadence': ?_$IncomeCadenceEnumMap[instance.incomeCadence],
      'date': instance.date,
      'detail': instance.detail.toJson(),
      'currency': instance.currency,
      'amount': instance.amount,
    };

const _$IncomeCadenceEnumMap = {
  IncomeCadence.ONE_TIME: 'ONE_TIME',
  IncomeCadence.WEEKLY: 'WEEKLY',
  IncomeCadence.FORTNIGHTLY: 'FORTNIGHTLY',
  IncomeCadence.MONTHLY: 'MONTHLY',
  IncomeCadence.ANNUAL: 'ANNUAL',
};
