//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'income_update_detail.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IncomeUpdateDetail {
  /// Returns a new [IncomeUpdateDetail] instance.
  IncomeUpdateDetail({required this.comments});

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: true, includeIfNull: false)
  final String comments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeUpdateDetail && other.comments == comments;

  @override
  int get hashCode => comments.hashCode;

  factory IncomeUpdateDetail.fromJson(Map<String, dynamic> json) =>
      _$IncomeUpdateDetailFromJson(json);

  Map<String, dynamic> toJson() => _$IncomeUpdateDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
