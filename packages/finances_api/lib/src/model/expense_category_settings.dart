//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategorySettings {
  /// Returns a new [ExpenseCategorySettings] instance.
  ExpenseCategorySettings({required this.assignmentLookbackDays});

  /// Días que usa el servidor al aplicar las reglas de categorías.
  // minimum: 1
  @JsonKey(
    name: r'assignmentLookbackDays',
    required: true,
    includeIfNull: false,
  )
  final int assignmentLookbackDays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategorySettings &&
          other.assignmentLookbackDays == assignmentLookbackDays;

  @override
  int get hashCode => assignmentLookbackDays.hashCode;

  factory ExpenseCategorySettings.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategorySettingsFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategorySettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
