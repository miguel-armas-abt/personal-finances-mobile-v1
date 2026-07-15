// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_update_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IncomeUpdateRequestCWProxy {
  IncomeUpdateRequest incomeType(String? incomeType);

  IncomeUpdateRequest incomeCadence(IncomeCadence? incomeCadence);

  IncomeUpdateRequest date(String? date);

  IncomeUpdateRequest detail(IncomeUpdateDetail detail);

  IncomeUpdateRequest currency(String currency);

  IncomeUpdateRequest amount(String amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeUpdateRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeUpdateRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeUpdateRequest call({
    String? incomeType,
    IncomeCadence? incomeCadence,
    String? date,
    IncomeUpdateDetail detail,
    String currency,
    String amount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIncomeUpdateRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIncomeUpdateRequest.copyWith.fieldName(...)`
class _$IncomeUpdateRequestCWProxyImpl implements _$IncomeUpdateRequestCWProxy {
  const _$IncomeUpdateRequestCWProxyImpl(this._value);

  final IncomeUpdateRequest _value;

  @override
  IncomeUpdateRequest incomeType(String? incomeType) =>
      this(incomeType: incomeType);

  @override
  IncomeUpdateRequest incomeCadence(IncomeCadence? incomeCadence) =>
      this(incomeCadence: incomeCadence);

  @override
  IncomeUpdateRequest date(String? date) => this(date: date);

  @override
  IncomeUpdateRequest detail(IncomeUpdateDetail detail) => this(detail: detail);

  @override
  IncomeUpdateRequest currency(String currency) => this(currency: currency);

  @override
  IncomeUpdateRequest amount(String amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeUpdateRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeUpdateRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeUpdateRequest call({
    Object? incomeType = const $CopyWithPlaceholder(),
    Object? incomeCadence = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return IncomeUpdateRequest(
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
          : date as String?,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as IncomeUpdateDetail,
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

extension $IncomeUpdateRequestCopyWith on IncomeUpdateRequest {
  /// Returns a callable class that can be used as follows: `instanceOfIncomeUpdateRequest.copyWith(...)` or like so:`instanceOfIncomeUpdateRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IncomeUpdateRequestCWProxy get copyWith =>
      _$IncomeUpdateRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IncomeUpdateRequest _$IncomeUpdateRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IncomeUpdateRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['detail', 'currency', 'amount']);
      final val = IncomeUpdateRequest(
        incomeType: $checkedConvert('incomeType', (v) => v as String?),
        incomeCadence: $checkedConvert(
          'incomeCadence',
          (v) => $enumDecodeNullable(_$IncomeCadenceEnumMap, v),
        ),
        date: $checkedConvert('date', (v) => v as String?),
        detail: $checkedConvert(
          'detail',
          (v) => IncomeUpdateDetail.fromJson(v as Map<String, dynamic>),
        ),
        currency: $checkedConvert('currency', (v) => v as String),
        amount: $checkedConvert('amount', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$IncomeUpdateRequestToJson(
  IncomeUpdateRequest instance,
) => <String, dynamic>{
  'incomeType': ?instance.incomeType,
  'incomeCadence': ?_$IncomeCadenceEnumMap[instance.incomeCadence],
  'date': ?instance.date,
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
