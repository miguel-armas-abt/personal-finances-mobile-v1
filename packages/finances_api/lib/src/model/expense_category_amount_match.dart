//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_amount_match.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryAmountMatch {
  /// Returns a new [ExpenseCategoryAmountMatch] instance.
  ExpenseCategoryAmountMatch({
    required this.operator_,

    required this.value,

    this.upperValue,
  });

  @JsonKey(name: r'operator', required: true, includeIfNull: false)
  final String operator_;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final String value;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'upperValue', required: false, includeIfNull: false)
  final String? upperValue;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryAmountMatch &&
          other.operator_ == operator_ &&
          other.value == value &&
          other.upperValue == upperValue;

  @override
  int get hashCode => operator_.hashCode + value.hashCode + upperValue.hashCode;

  factory ExpenseCategoryAmountMatch.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryAmountMatchFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryAmountMatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
