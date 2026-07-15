//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_sync_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseSyncSettings {
  /// Returns a new [ExpenseSyncSettings] instance.
  ExpenseSyncSettings({required this.initialCheckpointLookbackDays});

  /// Días que usa el servidor para crear el checkpoint inicial de sincronización.
  @JsonKey(
    name: r'initialCheckpointLookbackDays',
    required: true,
    includeIfNull: false,
  )
  final int initialCheckpointLookbackDays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseSyncSettings &&
          other.initialCheckpointLookbackDays == initialCheckpointLookbackDays;

  @override
  int get hashCode => initialCheckpointLookbackDays.hashCode;

  factory ExpenseSyncSettings.fromJson(Map<String, dynamic> json) =>
      _$ExpenseSyncSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseSyncSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
