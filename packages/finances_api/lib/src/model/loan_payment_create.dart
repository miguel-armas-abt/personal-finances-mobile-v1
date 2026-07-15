//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'loan_payment_create.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoanPaymentCreate {
  /// Returns a new [LoanPaymentCreate] instance.
  LoanPaymentCreate({
    required this.amount,

    required this.date,

    this.comments,

    this.transactionId,

    this.requestId,
  });

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final String amount;

  /// Fecha en formato ISO-8601.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: false, includeIfNull: false)
  final String? comments;

  /// Identificador único del gasto.
  @JsonKey(name: r'transactionId', required: false, includeIfNull: false)
  final String? transactionId;

  /// Clave opcional que permite reintentar la misma operación sin duplicarla.
  @JsonKey(name: r'requestId', required: false, includeIfNull: false)
  final String? requestId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanPaymentCreate &&
          other.amount == amount &&
          other.date == date &&
          other.comments == comments &&
          other.transactionId == transactionId &&
          other.requestId == requestId;

  @override
  int get hashCode =>
      amount.hashCode +
      date.hashCode +
      comments.hashCode +
      transactionId.hashCode +
      requestId.hashCode;

  factory LoanPaymentCreate.fromJson(Map<String, dynamic> json) =>
      _$LoanPaymentCreateFromJson(json);

  Map<String, dynamic> toJson() => _$LoanPaymentCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
