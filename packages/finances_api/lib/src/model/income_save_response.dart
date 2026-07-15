//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'income_save_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IncomeSaveResponse {
  /// Returns a new [IncomeSaveResponse] instance.
  IncomeSaveResponse({required this.incomeId});

  /// Identificador único del gasto.
  @JsonKey(name: r'incomeId', required: true, includeIfNull: false)
  final String incomeId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeSaveResponse && other.incomeId == incomeId;

  @override
  int get hashCode => incomeId.hashCode;

  factory IncomeSaveResponse.fromJson(Map<String, dynamic> json) =>
      _$IncomeSaveResponseFromJson(json);

  Map<String, dynamic> toJson() => _$IncomeSaveResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
