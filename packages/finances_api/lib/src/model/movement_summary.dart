//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/daily_movement_total_dto.dart';
import 'package:finances_api/src/model/movement_direction_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementSummary {
  /// Returns a new [MovementSummary] instance.
  MovementSummary({
    required this.expenses,

    required this.incomes,

    required this.netDays,
  });

  @JsonKey(name: r'expenses', required: true, includeIfNull: false)
  final MovementDirectionSummary expenses;

  @JsonKey(name: r'incomes', required: true, includeIfNull: false)
  final MovementDirectionSummary incomes;

  /// Saldo diario en la moneda solicitada. Ingresos menos gastos.
  @JsonKey(name: r'netDays', required: true, includeIfNull: false)
  final List<DailyMovementTotalDto> netDays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementSummary &&
          other.expenses == expenses &&
          other.incomes == incomes &&
          other.netDays == netDays;

  @override
  int get hashCode => expenses.hashCode + incomes.hashCode + netDays.hashCode;

  factory MovementSummary.fromJson(Map<String, dynamic> json) =>
      _$MovementSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$MovementSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
