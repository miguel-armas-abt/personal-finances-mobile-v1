// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_movement_total_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DailyMovementTotalDtoCWProxy {
  DailyMovementTotalDto date(DateTime date);

  DailyMovementTotalDto totalAmount(String totalAmount);

  DailyMovementTotalDto currency(String currency);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DailyMovementTotalDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DailyMovementTotalDto(...).copyWith(id: 12, name: "My name")
  /// ````
  DailyMovementTotalDto call({
    DateTime date,
    String totalAmount,
    String currency,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDailyMovementTotalDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDailyMovementTotalDto.copyWith.fieldName(...)`
class _$DailyMovementTotalDtoCWProxyImpl
    implements _$DailyMovementTotalDtoCWProxy {
  const _$DailyMovementTotalDtoCWProxyImpl(this._value);

  final DailyMovementTotalDto _value;

  @override
  DailyMovementTotalDto date(DateTime date) => this(date: date);

  @override
  DailyMovementTotalDto totalAmount(String totalAmount) =>
      this(totalAmount: totalAmount);

  @override
  DailyMovementTotalDto currency(String currency) => this(currency: currency);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DailyMovementTotalDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DailyMovementTotalDto(...).copyWith(id: 12, name: "My name")
  /// ````
  DailyMovementTotalDto call({
    Object? date = const $CopyWithPlaceholder(),
    Object? totalAmount = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
  }) {
    return DailyMovementTotalDto(
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      totalAmount: totalAmount == const $CopyWithPlaceholder()
          ? _value.totalAmount
          // ignore: cast_nullable_to_non_nullable
          : totalAmount as String,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String,
    );
  }
}

extension $DailyMovementTotalDtoCopyWith on DailyMovementTotalDto {
  /// Returns a callable class that can be used as follows: `instanceOfDailyMovementTotalDto.copyWith(...)` or like so:`instanceOfDailyMovementTotalDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DailyMovementTotalDtoCWProxy get copyWith =>
      _$DailyMovementTotalDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyMovementTotalDto _$DailyMovementTotalDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DailyMovementTotalDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['date', 'totalAmount', 'currency']);
  final val = DailyMovementTotalDto(
    date: $checkedConvert('date', (v) => DateTime.parse(v as String)),
    totalAmount: $checkedConvert('totalAmount', (v) => v as String),
    currency: $checkedConvert('currency', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$DailyMovementTotalDtoToJson(
  DailyMovementTotalDto instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'totalAmount': instance.totalAmount,
  'currency': instance.currency,
};
