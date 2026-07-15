//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/loan_direction.dart';
import 'package:finances_api/src/model/loan_status.dart';
import 'package:finances_api/src/model/loan_payment_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'loan_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoanResponse {
  /// Returns a new [LoanResponse] instance.
  LoanResponse({
    required this.id,

    required this.direction,

    required this.counterparty,

    required this.currency,

    required this.principal,

    required this.interest,

    required this.dueDate,

    required this.date,

    this.comments,

    required this.principalTransactionId,

    required this.paid,

    required this.remaining,

    required this.overdue,

    required this.status,

    required this.payments,
  });

  /// Identificador único del gasto.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'direction', required: true, includeIfNull: false)
  final LoanDirection direction;

  @JsonKey(name: r'counterparty', required: true, includeIfNull: false)
  final String counterparty;

  /// Código de moneda del gasto. UNKNOWN indica que no se pudo inferir.
  @JsonKey(name: r'currency', required: true, includeIfNull: false)
  final String currency;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'principal', required: true, includeIfNull: false)
  final String principal;

  /// Monto decimal.
  @JsonKey(name: r'interest', required: true, includeIfNull: false)
  final String interest;

  /// Calendar date (YYYY-MM-DD).
  @JsonKey(name: r'dueDate', required: true, includeIfNull: false)
  final String dueDate;

  /// Fecha en formato ISO-8601.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Comentario asociado al gasto.
  @JsonKey(name: r'comments', required: false, includeIfNull: false)
  final String? comments;

  /// Identificador único del gasto.
  @JsonKey(
    name: r'principalTransactionId',
    required: true,
    includeIfNull: false,
  )
  final String principalTransactionId;

  /// Monto decimal.
  @JsonKey(name: r'paid', required: true, includeIfNull: false)
  final String paid;

  /// Monto decimal.
  @JsonKey(name: r'remaining', required: true, includeIfNull: false)
  final String remaining;

  /// Indica si el préstamo pendiente venció en la fecha local de la cuenta.
  @JsonKey(name: r'overdue', required: true, includeIfNull: false)
  final bool overdue;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final LoanStatus status;

  @JsonKey(name: r'payments', required: true, includeIfNull: false)
  final List<LoanPaymentResponse> payments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanResponse &&
          other.id == id &&
          other.direction == direction &&
          other.counterparty == counterparty &&
          other.currency == currency &&
          other.principal == principal &&
          other.interest == interest &&
          other.dueDate == dueDate &&
          other.date == date &&
          other.comments == comments &&
          other.principalTransactionId == principalTransactionId &&
          other.paid == paid &&
          other.remaining == remaining &&
          other.overdue == overdue &&
          other.status == status &&
          other.payments == payments;

  @override
  int get hashCode =>
      id.hashCode +
      direction.hashCode +
      counterparty.hashCode +
      currency.hashCode +
      principal.hashCode +
      interest.hashCode +
      dueDate.hashCode +
      date.hashCode +
      comments.hashCode +
      principalTransactionId.hashCode +
      paid.hashCode +
      remaining.hashCode +
      overdue.hashCode +
      status.hashCode +
      payments.hashCode;

  factory LoanResponse.fromJson(Map<String, dynamic> json) =>
      _$LoanResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoanResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
