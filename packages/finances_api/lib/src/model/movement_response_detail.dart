//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/movement_response_source.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_response_detail.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementResponseDetail {
  /// Returns a new [MovementResponseDetail] instance.
  MovementResponseDetail({
    this.categoryId,

    this.category,

    this.comments,

    this.recipient,

    this.source_,
  });

  /// ObjectId nativo de MongoDB, representado como texto hexadecimal.
  @JsonKey(name: r'categoryId', required: false, includeIfNull: false)
  final String? categoryId;

  /// Categoría principal del gasto.
  @JsonKey(name: r'category', required: false, includeIfNull: false)
  final String? category;

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: false, includeIfNull: false)
  final String? comments;

  /// Texto contenido en destinatario del gasto.
  @JsonKey(name: r'recipient', required: false, includeIfNull: false)
  final String? recipient;

  @JsonKey(name: r'source', required: false, includeIfNull: false)
  final MovementResponseSource? source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementResponseDetail &&
          other.categoryId == categoryId &&
          other.category == category &&
          other.comments == comments &&
          other.recipient == recipient &&
          other.source_ == source_;

  @override
  int get hashCode =>
      categoryId.hashCode +
      category.hashCode +
      comments.hashCode +
      recipient.hashCode +
      source_.hashCode;

  factory MovementResponseDetail.fromJson(Map<String, dynamic> json) =>
      _$MovementResponseDetailFromJson(json);

  Map<String, dynamic> toJson() => _$MovementResponseDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
