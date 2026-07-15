//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Periodicidad descriptiva del ingreso. No genera movimientos futuros.
enum IncomeCadence {
  /// Periodicidad descriptiva del ingreso. No genera movimientos futuros.
  @JsonValue(r'ONE_TIME')
  ONE_TIME(r'ONE_TIME'),

  /// Periodicidad descriptiva del ingreso. No genera movimientos futuros.
  @JsonValue(r'WEEKLY')
  WEEKLY(r'WEEKLY'),

  /// Periodicidad descriptiva del ingreso. No genera movimientos futuros.
  @JsonValue(r'FORTNIGHTLY')
  FORTNIGHTLY(r'FORTNIGHTLY'),

  /// Periodicidad descriptiva del ingreso. No genera movimientos futuros.
  @JsonValue(r'MONTHLY')
  MONTHLY(r'MONTHLY'),

  /// Periodicidad descriptiva del ingreso. No genera movimientos futuros.
  @JsonValue(r'ANNUAL')
  ANNUAL(r'ANNUAL');

  const IncomeCadence(this.value);

  final String value;

  @override
  String toString() => value;
}
