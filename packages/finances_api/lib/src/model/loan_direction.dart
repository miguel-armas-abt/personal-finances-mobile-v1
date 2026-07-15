//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Deuda que otra persona tiene con la cuenta o que la cuenta tiene con otra persona.
enum LoanDirection {
  /// Deuda que otra persona tiene con la cuenta o que la cuenta tiene con otra persona.
  @JsonValue(r'RECEIVABLE')
  RECEIVABLE(r'RECEIVABLE'),

  /// Deuda que otra persona tiene con la cuenta o que la cuenta tiene con otra persona.
  @JsonValue(r'PAYABLE')
  PAYABLE(r'PAYABLE');

  const LoanDirection(this.value);

  final String value;

  @override
  String toString() => value;
}
