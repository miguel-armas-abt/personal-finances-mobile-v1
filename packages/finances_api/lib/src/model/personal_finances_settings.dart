//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'personal_finances_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PersonalFinancesSettings {
  /// Returns a new [PersonalFinancesSettings] instance.
  PersonalFinancesSettings({required this.expenses});

  @JsonKey(name: r'expenses', required: true, includeIfNull: false)
  final ExpenseSettings expenses;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonalFinancesSettings && other.expenses == expenses;

  @override
  int get hashCode => expenses.hashCode;

  factory PersonalFinancesSettings.fromJson(Map<String, dynamic> json) =>
      _$PersonalFinancesSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$PersonalFinancesSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
