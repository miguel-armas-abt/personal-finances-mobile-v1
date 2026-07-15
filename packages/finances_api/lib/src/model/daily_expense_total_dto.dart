//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'daily_expense_total_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DailyExpenseTotalDto {
  /// Returns a new [DailyExpenseTotalDto] instance.
  DailyExpenseTotalDto({
    required this.date,

    required this.totalAmount,

    required this.currency,
  });

  /// Calendar day in America/Lima.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final DateTime date;

  /// Sum converted to the requested currency.
  @JsonKey(name: r'totalAmount', required: true, includeIfNull: false)
  final String totalAmount;

  @JsonKey(name: r'currency', required: true, includeIfNull: false)
  final String currency;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyExpenseTotalDto &&
          other.date == date &&
          other.totalAmount == totalAmount &&
          other.currency == currency;

  @override
  int get hashCode => date.hashCode + totalAmount.hashCode + currency.hashCode;

  factory DailyExpenseTotalDto.fromJson(Map<String, dynamic> json) =>
      _$DailyExpenseTotalDtoFromJson(json);

  Map<String, dynamic> toJson() => _$DailyExpenseTotalDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
