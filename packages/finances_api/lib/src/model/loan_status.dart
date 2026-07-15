//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum LoanStatus {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'PAID')
  PAID(r'PAID');

  const LoanStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
