//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_response_source.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementResponseSource {
  /// Returns a new [MovementResponseSource] instance.
  MovementResponseSource({required this.code, required this.shortDescription});

  /// Origen o medio desde el cual se generó el gasto.
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  /// Descripción breve del origen definida en el catálogo de recibos.
  @JsonKey(name: r'shortDescription', required: true, includeIfNull: false)
  final String shortDescription;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementResponseSource &&
          other.code == code &&
          other.shortDescription == shortDescription;

  @override
  int get hashCode => code.hashCode + shortDescription.hashCode;

  factory MovementResponseSource.fromJson(Map<String, dynamic> json) =>
      _$MovementResponseSourceFromJson(json);

  Map<String, dynamic> toJson() => _$MovementResponseSourceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
