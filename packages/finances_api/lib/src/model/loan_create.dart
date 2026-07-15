//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/loan_direction.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'loan_create.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoanCreate {
  /// Returns a new [LoanCreate] instance.
  LoanCreate({
    required this.direction,

    required this.counterparty,

    required this.currency,

    required this.principal,

    this.interest,

    required this.dueDate,

    required this.date,

    this.comments,

    this.transactionId,

    this.requestId,
  });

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

  /// Importe fijo de interés en la misma moneda, igual a cero si se omite.
  @JsonKey(name: r'interest', required: false, includeIfNull: false)
  final String? interest;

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
  @JsonKey(name: r'transactionId', required: false, includeIfNull: false)
  final String? transactionId;

  /// Clave opcional que permite reintentar la misma operación sin duplicarla.
  @JsonKey(name: r'requestId', required: false, includeIfNull: false)
  final String? requestId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanCreate &&
          other.direction == direction &&
          other.counterparty == counterparty &&
          other.currency == currency &&
          other.principal == principal &&
          other.interest == interest &&
          other.dueDate == dueDate &&
          other.date == date &&
          other.comments == comments &&
          other.transactionId == transactionId &&
          other.requestId == requestId;

  @override
  int get hashCode =>
      direction.hashCode +
      counterparty.hashCode +
      currency.hashCode +
      principal.hashCode +
      interest.hashCode +
      dueDate.hashCode +
      date.hashCode +
      comments.hashCode +
      transactionId.hashCode +
      requestId.hashCode;

  factory LoanCreate.fromJson(Map<String, dynamic> json) =>
      _$LoanCreateFromJson(json);

  Map<String, dynamic> toJson() => _$LoanCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
