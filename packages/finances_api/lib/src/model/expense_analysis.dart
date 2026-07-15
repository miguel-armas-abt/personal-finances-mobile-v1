//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_analysis_currency.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_analysis.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseAnalysis {
  /// Returns a new [ExpenseAnalysis] instance.
  ExpenseAnalysis({required this.currencies});

  @JsonKey(name: r'currencies', required: true, includeIfNull: false)
  final List<ExpenseAnalysisCurrency> currencies;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseAnalysis && other.currencies == currencies;

  @override
  int get hashCode => currencies.hashCode;

  factory ExpenseAnalysis.fromJson(Map<String, dynamic> json) =>
      _$ExpenseAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseAnalysisToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
