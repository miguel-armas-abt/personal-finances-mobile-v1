//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_analysis_category.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_analysis_currency.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseAnalysisCurrency {
  /// Returns a new [ExpenseAnalysisCurrency] instance.
  ExpenseAnalysisCurrency({
    required this.currency,

    required this.totalAmount,

    required this.categories,
  });

  /// Código de moneda del gasto. UNKNOWN indica que no se pudo inferir.
  @JsonKey(name: r'currency', required: true, includeIfNull: false)
  final String currency;

  /// Monto decimal.
  @JsonKey(name: r'totalAmount', required: true, includeIfNull: false)
  final String totalAmount;

  @JsonKey(name: r'categories', required: true, includeIfNull: false)
  final List<ExpenseAnalysisCategory> categories;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseAnalysisCurrency &&
          other.currency == currency &&
          other.totalAmount == totalAmount &&
          other.categories == categories;

  @override
  int get hashCode =>
      currency.hashCode + totalAmount.hashCode + categories.hashCode;

  factory ExpenseAnalysisCurrency.fromJson(Map<String, dynamic> json) =>
      _$ExpenseAnalysisCurrencyFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseAnalysisCurrencyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
