//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Dirección del movimiento financiero.
enum TransactionDirection {
  /// Dirección del movimiento financiero.
  @JsonValue(r'EXPENSE')
  EXPENSE(r'EXPENSE'),

  /// Dirección del movimiento financiero.
  @JsonValue(r'INCOME')
  INCOME(r'INCOME');

  const TransactionDirection(this.value);

  final String value;

  @override
  String toString() => value;
}
