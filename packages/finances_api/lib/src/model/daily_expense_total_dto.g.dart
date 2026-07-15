// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_expense_total_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DailyExpenseTotalDtoCWProxy {
  DailyExpenseTotalDto date(DateTime date);

  DailyExpenseTotalDto totalAmount(String totalAmount);

  DailyExpenseTotalDto currency(String currency);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DailyExpenseTotalDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DailyExpenseTotalDto(...).copyWith(id: 12, name: "My name")
  /// ````
  DailyExpenseTotalDto call({
    DateTime date,
    String totalAmount,
    String currency,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDailyExpenseTotalDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDailyExpenseTotalDto.copyWith.fieldName(...)`
class _$DailyExpenseTotalDtoCWProxyImpl
    implements _$DailyExpenseTotalDtoCWProxy {
  const _$DailyExpenseTotalDtoCWProxyImpl(this._value);

  final DailyExpenseTotalDto _value;

  @override
  DailyExpenseTotalDto date(DateTime date) => this(date: date);

  @override
  DailyExpenseTotalDto totalAmount(String totalAmount) =>
      this(totalAmount: totalAmount);

  @override
  DailyExpenseTotalDto currency(String currency) => this(currency: currency);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DailyExpenseTotalDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DailyExpenseTotalDto(...).copyWith(id: 12, name: "My name")
  /// ````
  DailyExpenseTotalDto call({
    Object? date = const $CopyWithPlaceholder(),
    Object? totalAmount = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
  }) {
    return DailyExpenseTotalDto(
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

extension $DailyExpenseTotalDtoCopyWith on DailyExpenseTotalDto {
  /// Returns a callable class that can be used as follows: `instanceOfDailyExpenseTotalDto.copyWith(...)` or like so:`instanceOfDailyExpenseTotalDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DailyExpenseTotalDtoCWProxy get copyWith =>
      _$DailyExpenseTotalDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyExpenseTotalDto _$DailyExpenseTotalDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DailyExpenseTotalDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['date', 'totalAmount', 'currency']);
  final val = DailyExpenseTotalDto(
    date: $checkedConvert('date', (v) => DateTime.parse(v as String)),
    totalAmount: $checkedConvert('totalAmount', (v) => v as String),
    currency: $checkedConvert('currency', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$DailyExpenseTotalDtoToJson(
  DailyExpenseTotalDto instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'totalAmount': instance.totalAmount,
  'currency': instance.currency,
};
