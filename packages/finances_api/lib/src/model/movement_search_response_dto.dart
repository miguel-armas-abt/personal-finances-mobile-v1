//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/movement_response_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_search_response_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementSearchResponseDto {
  /// Returns a new [MovementSearchResponseDto] instance.
  MovementSearchResponseDto({this.movements, this.nextCursor});

  /// Lista de movimientos encontrados.
  @JsonKey(name: r'movements', required: false, includeIfNull: false)
  final List<MovementResponseDto>? movements;

  /// Cursor codificado para continuar la paginación.
  @JsonKey(name: r'nextCursor', required: false, includeIfNull: false)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementSearchResponseDto &&
          other.movements == movements &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode => movements.hashCode + nextCursor.hashCode;

  factory MovementSearchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MovementSearchResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MovementSearchResponseDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
