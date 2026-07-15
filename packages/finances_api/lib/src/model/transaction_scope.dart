//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Conjunto de movimientos para la búsqueda.
enum TransactionScope {
  /// Conjunto de movimientos para la búsqueda.
  @JsonValue(r'EXPENSE')
  EXPENSE(r'EXPENSE'),

  /// Conjunto de movimientos para la búsqueda.
  @JsonValue(r'INCOME')
  INCOME(r'INCOME'),

  /// Conjunto de movimientos para la búsqueda.
  @JsonValue(r'ALL')
  ALL(r'ALL');

  const TransactionScope(this.value);

  final String value;

  @override
  String toString() => value;
}
