//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_limit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryLimit {
  /// Returns a new [ExpenseCategoryLimit] instance.
  ExpenseCategoryLimit({
    required this.amount,

    required this.isExceeded,

    required this.usageRatio,

    required this.balance,
  });

  /// Monto del gasto. Debe ser mayor a cero.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final String amount;

  /// Indica si el límite fue excedido.
  @JsonKey(name: r'isExceeded', required: true, includeIfNull: false)
  final bool isExceeded;

  /// Fracción del límite consumido para la barra de progreso.
  // minimum: 0
  // maximum: 1
  @JsonKey(name: r'usageRatio', required: true, includeIfNull: false)
  final double usageRatio;

  /// Monto decimal.
  @JsonKey(name: r'balance', required: true, includeIfNull: false)
  final String balance;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryLimit &&
          other.amount == amount &&
          other.isExceeded == isExceeded &&
          other.usageRatio == usageRatio &&
          other.balance == balance;

  @override
  int get hashCode =>
      amount.hashCode +
      isExceeded.hashCode +
      usageRatio.hashCode +
      balance.hashCode;

  factory ExpenseCategoryLimit.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryLimitFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryLimitToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
