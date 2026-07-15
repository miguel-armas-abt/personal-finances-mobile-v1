// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_search_response_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementSearchResponseDtoCWProxy {
  MovementSearchResponseDto movements(List<MovementResponseDto>? movements);

  MovementSearchResponseDto nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementSearchResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementSearchResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementSearchResponseDto call({
    List<MovementResponseDto>? movements,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementSearchResponseDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementSearchResponseDto.copyWith.fieldName(...)`
class _$MovementSearchResponseDtoCWProxyImpl
    implements _$MovementSearchResponseDtoCWProxy {
  const _$MovementSearchResponseDtoCWProxyImpl(this._value);

  final MovementSearchResponseDto _value;

  @override
  MovementSearchResponseDto movements(List<MovementResponseDto>? movements) =>
      this(movements: movements);

  @override
  MovementSearchResponseDto nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementSearchResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementSearchResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementSearchResponseDto call({
    Object? movements = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return MovementSearchResponseDto(
      movements: movements == const $CopyWithPlaceholder()
          ? _value.movements
          // ignore: cast_nullable_to_non_nullable
          : movements as List<MovementResponseDto>?,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $MovementSearchResponseDtoCopyWith on MovementSearchResponseDto {
  /// Returns a callable class that can be used as follows: `instanceOfMovementSearchResponseDto.copyWith(...)` or like so:`instanceOfMovementSearchResponseDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementSearchResponseDtoCWProxy get copyWith =>
      _$MovementSearchResponseDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementSearchResponseDto _$MovementSearchResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovementSearchResponseDto', json, ($checkedConvert) {
  final val = MovementSearchResponseDto(
    movements: $checkedConvert(
      'movements',
      (v) => (v as List<dynamic>?)
          ?.map((e) => MovementResponseDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$MovementSearchResponseDtoToJson(
  MovementSearchResponseDto instance,
) => <String, dynamic>{
  'movements': ?instance.movements?.map((e) => e.toJson()).toList(),
  'nextCursor': ?instance.nextCursor,
};
