//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_sync_response_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementSyncResponseDto {
  /// Returns a new [MovementSyncResponseDto] instance.
  MovementSyncResponseDto({this.gmailMessageIds});

  /// Lista de identificadores de mensajes Gmail asociados a los movimientos guardados durante el proceso de refresco.
  @JsonKey(name: r'gmailMessageIds', required: false, includeIfNull: false)
  final List<String>? gmailMessageIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementSyncResponseDto &&
          other.gmailMessageIds == gmailMessageIds;

  @override
  int get hashCode => gmailMessageIds.hashCode;

  factory MovementSyncResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MovementSyncResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MovementSyncResponseDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
