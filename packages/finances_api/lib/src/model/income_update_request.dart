//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/income_cadence.dart';
import 'package:finances_api/src/model/income_update_detail.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'income_update_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IncomeUpdateRequest {
  /// Returns a new [IncomeUpdateRequest] instance.
  IncomeUpdateRequest({
    this.incomeType,

    this.incomeCadence,

    this.date,

    required this.detail,

    required this.currency,

    required this.amount,
  });

  /// Identificador opcional del tipo de ingreso.
  @JsonKey(name: r'incomeType', required: false, includeIfNull: false)
  final String? incomeType;

  @JsonKey(name: r'incomeCadence', required: false, includeIfNull: false)
  final IncomeCadence? incomeCadence;

  /// Fecha en formato ISO-8601.
  @JsonKey(name: r'date', required: false, includeIfNull: false)
  final String? date;

  @JsonKey(name: r'detail', required: true, includeIfNull: false)
  final IncomeUpdateDetail detail;

  /// Código de moneda del gasto. UNKNOWN indica que no se pudo inferir.
  @JsonKey(name: r'currency', required: true, includeIfNull: false)
  final String currency;

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final String amount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeUpdateRequest &&
          other.incomeType == incomeType &&
          other.incomeCadence == incomeCadence &&
          other.date == date &&
          other.detail == detail &&
          other.currency == currency &&
          other.amount == amount;

  @override
  int get hashCode =>
      incomeType.hashCode +
      incomeCadence.hashCode +
      date.hashCode +
      detail.hashCode +
      currency.hashCode +
      amount.hashCode;

  factory IncomeUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$IncomeUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$IncomeUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
