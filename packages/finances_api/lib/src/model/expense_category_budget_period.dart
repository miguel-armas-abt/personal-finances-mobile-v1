//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Período calendario en la zona horaria de la cuenta que determina qué gastos consumen el límite.
enum ExpenseCategoryBudgetPeriod {
  /// Período calendario en la zona horaria de la cuenta que determina qué gastos consumen el límite.
  @JsonValue(r'MONTHLY')
  MONTHLY(r'MONTHLY'),

  /// Período calendario en la zona horaria de la cuenta que determina qué gastos consumen el límite.
  @JsonValue(r'ANNUAL')
  ANNUAL(r'ANNUAL');

  const ExpenseCategoryBudgetPeriod(this.value);

  final String value;

  @override
  String toString() => value;
}
