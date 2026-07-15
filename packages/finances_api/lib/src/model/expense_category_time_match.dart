//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_time_match.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryTimeMatch {
  /// Returns a new [ExpenseCategoryTimeMatch] instance.
  ExpenseCategoryTimeMatch({
    required this.operator_,

    required this.value,

    this.upperValue,
  });

  @JsonKey(name: r'operator', required: true, includeIfNull: false)
  final String operator_;

  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final String value;

  @JsonKey(name: r'upperValue', required: false, includeIfNull: false)
  final String? upperValue;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryTimeMatch &&
          other.operator_ == operator_ &&
          other.value == value &&
          other.upperValue == upperValue;

  @override
  int get hashCode => operator_.hashCode + value.hashCode + upperValue.hashCode;

  factory ExpenseCategoryTimeMatch.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryTimeMatchFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryTimeMatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
