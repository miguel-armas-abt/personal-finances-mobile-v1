//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Papel de un movimiento vinculado al préstamo.
enum LoanMovement {
  /// Papel de un movimiento vinculado al préstamo.
  @JsonValue(r'PRINCIPAL')
  PRINCIPAL(r'PRINCIPAL'),

  /// Papel de un movimiento vinculado al préstamo.
  @JsonValue(r'PAYMENT')
  PAYMENT(r'PAYMENT');

  const LoanMovement(this.value);

  final String value;

  @override
  String toString() => value;
}
