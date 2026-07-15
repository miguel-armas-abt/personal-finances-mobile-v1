//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_category_amount_match.dart';
import 'package:finances_api/src/model/expense_category_time_match.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_match.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryMatch {
  /// Returns a new [ExpenseCategoryMatch] instance.
  ExpenseCategoryMatch({this.amount, this.time, this.days});

  @JsonKey(name: r'amount', required: false, includeIfNull: false)
  final ExpenseCategoryAmountMatch? amount;

  @JsonKey(name: r'time', required: false, includeIfNull: false)
  final ExpenseCategoryTimeMatch? time;

  /// Días de la semana en la zona horaria de la cuenta. Si hay varios, basta uno.
  @JsonKey(name: r'days', required: false, includeIfNull: false)
  final Set<String>? days;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryMatch &&
          other.amount == amount &&
          other.time == time &&
          other.days == days;

  @override
  int get hashCode => amount.hashCode + time.hashCode + days.hashCode;

  factory ExpenseCategoryMatch.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryMatchFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryMatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
