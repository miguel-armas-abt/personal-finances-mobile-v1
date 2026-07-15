//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'income_save_detail.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IncomeSaveDetail {
  /// Returns a new [IncomeSaveDetail] instance.
  IncomeSaveDetail({this.comments, required this.source_});

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: false, includeIfNull: false)
  final String? comments;

  /// Origen o medio desde el cual se generó el gasto.
  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final String source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeSaveDetail &&
          other.comments == comments &&
          other.source_ == source_;

  @override
  int get hashCode => comments.hashCode + source_.hashCode;

  factory IncomeSaveDetail.fromJson(Map<String, dynamic> json) =>
      _$IncomeSaveDetailFromJson(json);

  Map<String, dynamic> toJson() => _$IncomeSaveDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
