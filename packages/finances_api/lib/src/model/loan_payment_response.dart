//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'loan_payment_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoanPaymentResponse {
  /// Returns a new [LoanPaymentResponse] instance.
  LoanPaymentResponse({
    required this.transactionId,

    required this.amount,

    required this.date,

    this.amountAndDateEditable,

    this.comments,
  });

  /// Identificador único del gasto.
  @JsonKey(name: r'transactionId', required: true, includeIfNull: false)
  final String transactionId;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final String amount;

  /// Fecha en formato ISO-8601.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Permite modificar el importe y la fecha de abonos sin comprobante de Gmail.
  @JsonKey(
    name: r'amountAndDateEditable',
    required: false,
    includeIfNull: false,
  )
  final bool? amountAndDateEditable;

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: false, includeIfNull: false)
  final String? comments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanPaymentResponse &&
          other.transactionId == transactionId &&
          other.amount == amount &&
          other.date == date &&
          other.amountAndDateEditable == amountAndDateEditable &&
          other.comments == comments;

  @override
  int get hashCode =>
      transactionId.hashCode +
      amount.hashCode +
      date.hashCode +
      amountAndDateEditable.hashCode +
      comments.hashCode;

  factory LoanPaymentResponse.fromJson(Map<String, dynamic> json) =>
      _$LoanPaymentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoanPaymentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
