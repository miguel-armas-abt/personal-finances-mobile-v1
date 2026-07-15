//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/daily_movement_total_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_direction_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementDirectionSummary {
  /// Returns a new [MovementDirectionSummary] instance.
  MovementDirectionSummary({required this.totalAmount, required this.days});

  /// Monto decimal.
  @JsonKey(name: r'totalAmount', required: true, includeIfNull: false)
  final String totalAmount;

  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<DailyMovementTotalDto> days;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementDirectionSummary &&
          other.totalAmount == totalAmount &&
          other.days == days;

  @override
  int get hashCode => totalAmount.hashCode + days.hashCode;

  factory MovementDirectionSummary.fromJson(Map<String, dynamic> json) =>
      _$MovementDirectionSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$MovementDirectionSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
