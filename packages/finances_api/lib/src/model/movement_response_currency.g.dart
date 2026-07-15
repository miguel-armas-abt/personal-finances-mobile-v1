// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_response_currency.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementResponseCurrencyCWProxy {
  MovementResponseCurrency code(String? code);

  MovementResponseCurrency symbol(String? symbol);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseCurrency(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseCurrency(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseCurrency call({String? code, String? symbol});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementResponseCurrency.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementResponseCurrency.copyWith.fieldName(...)`
class _$MovementResponseCurrencyCWProxyImpl
    implements _$MovementResponseCurrencyCWProxy {
  const _$MovementResponseCurrencyCWProxyImpl(this._value);

  final MovementResponseCurrency _value;

  @override
  MovementResponseCurrency code(String? code) => this(code: code);

  @override
  MovementResponseCurrency symbol(String? symbol) => this(symbol: symbol);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseCurrency(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseCurrency(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseCurrency call({
    Object? code = const $CopyWithPlaceholder(),
    Object? symbol = const $CopyWithPlaceholder(),
  }) {
    return MovementResponseCurrency(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String?,
      symbol: symbol == const $CopyWithPlaceholder()
          ? _value.symbol
          // ignore: cast_nullable_to_non_nullable
          : symbol as String?,
    );
  }
}

extension $MovementResponseCurrencyCopyWith on MovementResponseCurrency {
  /// Returns a callable class that can be used as follows: `instanceOfMovementResponseCurrency.copyWith(...)` or like so:`instanceOfMovementResponseCurrency.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementResponseCurrencyCWProxy get copyWith =>
      _$MovementResponseCurrencyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementResponseCurrency _$MovementResponseCurrencyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovementResponseCurrency', json, ($checkedConvert) {
  final val = MovementResponseCurrency(
    code: $checkedConvert('code', (v) => v as String?),
    symbol: $checkedConvert('symbol', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$MovementResponseCurrencyToJson(
  MovementResponseCurrency instance,
) => <String, dynamic>{'code': ?instance.code, 'symbol': ?instance.symbol};
