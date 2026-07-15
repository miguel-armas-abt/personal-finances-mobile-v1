// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_response_source.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementResponseSourceCWProxy {
  MovementResponseSource code(String code);

  MovementResponseSource shortDescription(String shortDescription);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseSource(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseSource call({String code, String shortDescription});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementResponseSource.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementResponseSource.copyWith.fieldName(...)`
class _$MovementResponseSourceCWProxyImpl
    implements _$MovementResponseSourceCWProxy {
  const _$MovementResponseSourceCWProxyImpl(this._value);

  final MovementResponseSource _value;

  @override
  MovementResponseSource code(String code) => this(code: code);

  @override
  MovementResponseSource shortDescription(String shortDescription) =>
      this(shortDescription: shortDescription);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseSource(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseSource call({
    Object? code = const $CopyWithPlaceholder(),
    Object? shortDescription = const $CopyWithPlaceholder(),
  }) {
    return MovementResponseSource(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      shortDescription: shortDescription == const $CopyWithPlaceholder()
          ? _value.shortDescription
          // ignore: cast_nullable_to_non_nullable
          : shortDescription as String,
    );
  }
}

extension $MovementResponseSourceCopyWith on MovementResponseSource {
  /// Returns a callable class that can be used as follows: `instanceOfMovementResponseSource.copyWith(...)` or like so:`instanceOfMovementResponseSource.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementResponseSourceCWProxy get copyWith =>
      _$MovementResponseSourceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementResponseSource _$MovementResponseSourceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovementResponseSource', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['code', 'shortDescription']);
  final val = MovementResponseSource(
    code: $checkedConvert('code', (v) => v as String),
    shortDescription: $checkedConvert('shortDescription', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$MovementResponseSourceToJson(
  MovementResponseSource instance,
) => <String, dynamic>{
  'code': instance.code,
  'shortDescription': instance.shortDescription,
};
