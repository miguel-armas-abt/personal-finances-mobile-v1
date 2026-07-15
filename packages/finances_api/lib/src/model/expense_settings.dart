//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/expense_sync_settings.dart';
import 'package:finances_api/src/model/expense_category_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseSettings {
  /// Returns a new [ExpenseSettings] instance.
  ExpenseSettings({required this.categories, required this.sync_});

  @JsonKey(name: r'categories', required: true, includeIfNull: false)
  final ExpenseCategorySettings categories;

  @JsonKey(name: r'sync', required: true, includeIfNull: false)
  final ExpenseSyncSettings sync_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseSettings &&
          other.categories == categories &&
          other.sync_ == sync_;

  @override
  int get hashCode => categories.hashCode + sync_.hashCode;

  factory ExpenseSettings.fromJson(Map<String, dynamic> json) =>
      _$ExpenseSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
