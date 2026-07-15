//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_category_currency.dart';
import 'package:finances_api/src/model/expense_category_limit.dart';
import 'package:finances_api/src/model/expense_category_match.dart';
import 'package:finances_api/src/model/expense_category_recipient_pattern_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryResponse {
  /// Returns a new [ExpenseCategoryResponse] instance.
  ExpenseCategoryResponse({
    this.id,

    this.name,

    this.icon,

    this.currency,

    this.limit,

    this.recipientPatterns,

    this.matching,
  });

  /// ObjectId nativo de MongoDB, representado como texto hexadecimal.
  @JsonKey(name: r'id', required: false, includeIfNull: false)
  final String? id;

  /// Categoría principal del gasto.
  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  /// Clave opcional del ícono que acompaña el nombre de la categoría.
  @JsonKey(name: r'icon', required: false, includeIfNull: false)
  final String? icon;

  @JsonKey(name: r'currency', required: false, includeIfNull: false)
  final ExpenseCategoryCurrency? currency;

  @JsonKey(name: r'limit', required: false, includeIfNull: false)
  final ExpenseCategoryLimit? limit;

  /// Basta una inclusion CONTAINS cuando hay inclusiones. Cualquier coincidencia NOT_CONTAINS descarta el gasto.
  @JsonKey(name: r'recipientPatterns', required: false, includeIfNull: false)
  final List<ExpenseCategoryRecipientPatternResponse>? recipientPatterns;

  @JsonKey(name: r'matching', required: false, includeIfNull: false)
  final ExpenseCategoryMatch? matching;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryResponse &&
          other.id == id &&
          other.name == name &&
          other.icon == icon &&
          other.currency == currency &&
          other.limit == limit &&
          other.recipientPatterns == recipientPatterns &&
          other.matching == matching;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      icon.hashCode +
      currency.hashCode +
      limit.hashCode +
      recipientPatterns.hashCode +
      matching.hashCode;

  factory ExpenseCategoryResponse.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
