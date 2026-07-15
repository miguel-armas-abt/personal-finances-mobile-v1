//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'loan_payment_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoanPaymentUpdate {
  /// Returns a new [LoanPaymentUpdate] instance.
  LoanPaymentUpdate({this.amount, this.date, this.comments});

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'amount', required: false, includeIfNull: false)
  final String? amount;

  /// Fecha en formato ISO-8601.
  @JsonKey(name: r'date', required: false, includeIfNull: false)
  final String? date;

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: false, includeIfNull: false)
  final String? comments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanPaymentUpdate &&
          other.amount == amount &&
          other.date == date &&
          other.comments == comments;

  @override
  int get hashCode => amount.hashCode + date.hashCode + comments.hashCode;

  factory LoanPaymentUpdate.fromJson(Map<String, dynamic> json) =>
      _$LoanPaymentUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$LoanPaymentUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
