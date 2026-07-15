// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CurrencyDtoCWProxy {
  CurrencyDto code(String code);

  CurrencyDto symbol(String symbol);

  CurrencyDto name(String name);

  CurrencyDto decimalPrecision(int decimalPrecision);

  CurrencyDto enabled(bool enabled);

  CurrencyDto default_(bool default_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CurrencyDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CurrencyDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CurrencyDto call({
    String code,
    String symbol,
    String name,
    int decimalPrecision,
    bool enabled,
    bool default_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCurrencyDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCurrencyDto.copyWith.fieldName(...)`
class _$CurrencyDtoCWProxyImpl implements _$CurrencyDtoCWProxy {
  const _$CurrencyDtoCWProxyImpl(this._value);

  final CurrencyDto _value;

  @override
  CurrencyDto code(String code) => this(code: code);

  @override
  CurrencyDto symbol(String symbol) => this(symbol: symbol);

  @override
  CurrencyDto name(String name) => this(name: name);

  @override
  CurrencyDto decimalPrecision(int decimalPrecision) =>
      this(decimalPrecision: decimalPrecision);

  @override
  CurrencyDto enabled(bool enabled) => this(enabled: enabled);

  @override
  CurrencyDto default_(bool default_) => this(default_: default_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CurrencyDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CurrencyDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CurrencyDto call({
    Object? code = const $CopyWithPlaceholder(),
    Object? symbol = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? decimalPrecision = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
    Object? default_ = const $CopyWithPlaceholder(),
  }) {
    return CurrencyDto(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      symbol: symbol == const $CopyWithPlaceholder()
          ? _value.symbol
          // ignore: cast_nullable_to_non_nullable
          : symbol as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      decimalPrecision: decimalPrecision == const $CopyWithPlaceholder()
          ? _value.decimalPrecision
          // ignore: cast_nullable_to_non_nullable
          : decimalPrecision as int,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      default_: default_ == const $CopyWithPlaceholder()
          ? _value.default_
          // ignore: cast_nullable_to_non_nullable
          : default_ as bool,
    );
  }
}

extension $CurrencyDtoCopyWith on CurrencyDto {
  /// Returns a callable class that can be used as follows: `instanceOfCurrencyDto.copyWith(...)` or like so:`instanceOfCurrencyDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CurrencyDtoCWProxy get copyWith => _$CurrencyDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CurrencyDto _$CurrencyDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CurrencyDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'code',
          'symbol',
          'name',
          'decimalPrecision',
          'enabled',
          'default',
        ],
      );
      final val = CurrencyDto(
        code: $checkedConvert('code', (v) => v as String),
        symbol: $checkedConvert('symbol', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        decimalPrecision: $checkedConvert(
          'decimalPrecision',
          (v) => (v as num).toInt(),
        ),
        enabled: $checkedConvert('enabled', (v) => v as bool),
        default_: $checkedConvert('default', (v) => v as bool),
      );
      return val;
    }, fieldKeyMap: const {'default_': 'default'});

Map<String, dynamic> _$CurrencyDtoToJson(CurrencyDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'symbol': instance.symbol,
      'name': instance.name,
      'decimalPrecision': instance.decimalPrecision,
      'enabled': instance.enabled,
      'default': instance.default_,
    };
