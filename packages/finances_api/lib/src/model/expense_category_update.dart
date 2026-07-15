//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_category_recipient_pattern_request.dart';
import 'package:finances_api/src/model/expense_category_match.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryUpdate {
  /// Returns a new [ExpenseCategoryUpdate] instance.
  ExpenseCategoryUpdate({
    required this.name,

    this.icon,

    this.currency,

    required this.limit,

    this.recipientPatterns,

    this.matching,

    this.updateExistingExpenses = true,
  });

  /// Categoría principal del gasto.
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  /// Omite icon para conservarlo o envía una cadena vacía para quitarlo.
  @JsonKey(name: r'icon', required: false, includeIfNull: false)
  final String? icon;

  /// Código de moneda del gasto. UNKNOWN indica que no se pudo inferir.
  @JsonKey(name: r'currency', required: false, includeIfNull: false)
  final String? currency;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'limit', required: true, includeIfNull: false)
  final String limit;

  @JsonKey(name: r'recipientPatterns', required: false, includeIfNull: false)
  final List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns;

  @JsonKey(name: r'matching', required: false, includeIfNull: false)
  final ExpenseCategoryMatch? matching;

  /// Actualiza el nombre visible de los gastos existentes al renombrar la categoría.
  @JsonKey(
    defaultValue: true,
    name: r'updateExistingExpenses',
    required: false,
    includeIfNull: false,
  )
  final bool? updateExistingExpenses;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryUpdate &&
          other.name == name &&
          other.icon == icon &&
          other.currency == currency &&
          other.limit == limit &&
          other.recipientPatterns == recipientPatterns &&
          other.matching == matching &&
          other.updateExistingExpenses == updateExistingExpenses;

  @override
  int get hashCode =>
      name.hashCode +
      icon.hashCode +
      currency.hashCode +
      limit.hashCode +
      recipientPatterns.hashCode +
      matching.hashCode +
      updateExistingExpenses.hashCode;

  factory ExpenseCategoryUpdate.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
