//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'loan_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoanUpdate {
  /// Returns a new [LoanUpdate] instance.
  LoanUpdate({required this.dueDate, required this.interest});

  /// Fecha calendario de vencimiento (YYYY-MM-DD).
  @JsonKey(name: r'dueDate', required: true, includeIfNull: false)
  final String dueDate;

  /// Monto decimal.
  @JsonKey(name: r'interest', required: true, includeIfNull: false)
  final String interest;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanUpdate &&
          other.dueDate == dueDate &&
          other.interest == interest;

  @override
  int get hashCode => dueDate.hashCode + interest.hashCode;

  factory LoanUpdate.fromJson(Map<String, dynamic> json) =>
      _$LoanUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$LoanUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
