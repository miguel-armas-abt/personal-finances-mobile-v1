//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_category_recipient_pattern_request.dart';
import 'package:finances_api/src/model/expense_category_budget_period.dart';
import 'package:finances_api/src/model/expense_category_icon.dart';
import 'package:finances_api/src/model/expense_category_match.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_create.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryCreate {
  /// Returns a new [ExpenseCategoryCreate] instance.
  ExpenseCategoryCreate({
    required this.name,

    this.icon,

    this.currency,

    required this.limit,

    this.budgetPeriod,

    this.recipientPatterns,

    this.matching,
  });

  /// Categoría principal del gasto.
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'icon', required: false, includeIfNull: false)
  final ExpenseCategoryIcon? icon;

  /// Código de moneda del gasto. UNKNOWN indica que no se pudo inferir.
  @JsonKey(name: r'currency', required: false, includeIfNull: false)
  final String? currency;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'limit', required: true, includeIfNull: false)
  final String limit;

  /// Si se omite, el límite es mensual.
  @JsonKey(name: r'budgetPeriod', required: false, includeIfNull: false)
  final ExpenseCategoryBudgetPeriod? budgetPeriod;

  @JsonKey(name: r'recipientPatterns', required: false, includeIfNull: false)
  final List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns;

  @JsonKey(name: r'matching', required: false, includeIfNull: false)
  final ExpenseCategoryMatch? matching;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryCreate &&
          other.name == name &&
          other.icon == icon &&
          other.currency == currency &&
          other.limit == limit &&
          other.budgetPeriod == budgetPeriod &&
          other.recipientPatterns == recipientPatterns &&
          other.matching == matching;

  @override
  int get hashCode =>
      name.hashCode +
      icon.hashCode +
      currency.hashCode +
      limit.hashCode +
      budgetPeriod.hashCode +
      recipientPatterns.hashCode +
      matching.hashCode;

  factory ExpenseCategoryCreate.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryCreateFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
