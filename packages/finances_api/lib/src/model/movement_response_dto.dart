//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/income_cadence.dart';
import 'package:finances_api/src/model/loan_movement.dart';
import 'package:finances_api/src/model/movement_response_detail.dart';
import 'package:finances_api/src/model/transaction_direction.dart';
import 'package:finances_api/src/model/movement_response_currency.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'movement_response_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovementResponseDto {
  /// Returns a new [MovementResponseDto] instance.
  MovementResponseDto({
    this.direction,

    this.incomeType,

    this.incomeCadence,

    this.loanId,

    this.loanMovement,

    this.id,

    this.gmailMessageId,

    this.date,

    this.detail,

    this.currency,

    this.amount,
  });

  @JsonKey(name: r'direction', required: false, includeIfNull: false)
  final TransactionDirection? direction;

  /// Identificador opcional del tipo de ingreso.
  @JsonKey(name: r'incomeType', required: false, includeIfNull: false)
  final String? incomeType;

  @JsonKey(name: r'incomeCadence', required: false, includeIfNull: false)
  final IncomeCadence? incomeCadence;

  /// Identificador único del gasto.
  @JsonKey(name: r'loanId', required: false, includeIfNull: false)
  final String? loanId;

  @JsonKey(name: r'loanMovement', required: false, includeIfNull: false)
  final LoanMovement? loanMovement;

  /// Identificador único del gasto.
  @JsonKey(name: r'id', required: false, includeIfNull: false)
  final String? id;

  /// Identificador del mensaje de Gmail asociado al gasto, si existe.
  @JsonKey(name: r'gmailMessageId', required: false, includeIfNull: false)
  final String? gmailMessageId;

  /// Instante UTC ISO-8601 del gasto.
  @JsonKey(name: r'date', required: false, includeIfNull: false)
  final DateTime? date;

  @JsonKey(name: r'detail', required: false, includeIfNull: false)
  final MovementResponseDetail? detail;

  @JsonKey(name: r'currency', required: false, includeIfNull: false)
  final MovementResponseCurrency? currency;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'amount', required: false, includeIfNull: false)
  final String? amount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovementResponseDto &&
          other.direction == direction &&
          other.incomeType == incomeType &&
          other.incomeCadence == incomeCadence &&
          other.loanId == loanId &&
          other.loanMovement == loanMovement &&
          other.id == id &&
          other.gmailMessageId == gmailMessageId &&
          other.date == date &&
          other.detail == detail &&
          other.currency == currency &&
          other.amount == amount;

  @override
  int get hashCode =>
      direction.hashCode +
      incomeType.hashCode +
      incomeCadence.hashCode +
      loanId.hashCode +
      loanMovement.hashCode +
      id.hashCode +
      gmailMessageId.hashCode +
      date.hashCode +
      detail.hashCode +
      currency.hashCode +
      amount.hashCode;

  factory MovementResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MovementResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MovementResponseDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
