//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_analysis_category.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseAnalysisCategory {
  /// Returns a new [ExpenseAnalysisCategory] instance.
  ExpenseAnalysisCategory({
    this.categoryId,

    this.name,

    required this.amount,

    required this.ratio,

    required this.percentage,
  });

  /// ObjectId nativo de MongoDB, representado como texto hexadecimal.
  @JsonKey(name: r'categoryId', required: false, includeIfNull: false)
  final String? categoryId;

  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  /// Monto decimal.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final String amount;

  // minimum: 0
  // maximum: 1
  @JsonKey(name: r'ratio', required: true, includeIfNull: false)
  final double ratio;

  // minimum: 0
  // maximum: 100
  @JsonKey(name: r'percentage', required: true, includeIfNull: false)
  final int percentage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseAnalysisCategory &&
          other.categoryId == categoryId &&
          other.name == name &&
          other.amount == amount &&
          other.ratio == ratio &&
          other.percentage == percentage;

  @override
  int get hashCode =>
      categoryId.hashCode +
      name.hashCode +
      amount.hashCode +
      ratio.hashCode +
      percentage.hashCode;

  factory ExpenseAnalysisCategory.fromJson(Map<String, dynamic> json) =>
      _$ExpenseAnalysisCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseAnalysisCategoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
