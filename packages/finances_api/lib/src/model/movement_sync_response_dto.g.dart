// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_sync_response_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementSyncResponseDtoCWProxy {
  MovementSyncResponseDto gmailMessageIds(List<String>? gmailMessageIds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementSyncResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementSyncResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementSyncResponseDto call({List<String>? gmailMessageIds});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementSyncResponseDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementSyncResponseDto.copyWith.fieldName(...)`
class _$MovementSyncResponseDtoCWProxyImpl
    implements _$MovementSyncResponseDtoCWProxy {
  const _$MovementSyncResponseDtoCWProxyImpl(this._value);

  final MovementSyncResponseDto _value;

  @override
  MovementSyncResponseDto gmailMessageIds(List<String>? gmailMessageIds) =>
      this(gmailMessageIds: gmailMessageIds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementSyncResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementSyncResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementSyncResponseDto call({
    Object? gmailMessageIds = const $CopyWithPlaceholder(),
  }) {
    return MovementSyncResponseDto(
      gmailMessageIds: gmailMessageIds == const $CopyWithPlaceholder()
          ? _value.gmailMessageIds
          // ignore: cast_nullable_to_non_nullable
          : gmailMessageIds as List<String>?,
    );
  }
}

extension $MovementSyncResponseDtoCopyWith on MovementSyncResponseDto {
  /// Returns a callable class that can be used as follows: `instanceOfMovementSyncResponseDto.copyWith(...)` or like so:`instanceOfMovementSyncResponseDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementSyncResponseDtoCWProxy get copyWith =>
      _$MovementSyncResponseDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementSyncResponseDto _$MovementSyncResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovementSyncResponseDto', json, ($checkedConvert) {
  final val = MovementSyncResponseDto(
    gmailMessageIds: $checkedConvert(
      'gmailMessageIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$MovementSyncResponseDtoToJson(
  MovementSyncResponseDto instance,
) => <String, dynamic>{'gmailMessageIds': ?instance.gmailMessageIds};
