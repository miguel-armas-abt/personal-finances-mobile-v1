//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:finances_api/src/model/sync_bank.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sync_bank_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SyncBankSettings {
  /// Returns a new [SyncBankSettings] instance.
  SyncBankSettings({required this.banks, required this.selectedBankCodes});

  @JsonKey(name: r'banks', required: true, includeIfNull: false)
  final List<SyncBank> banks;

  @JsonKey(name: r'selectedBankCodes', required: true, includeIfNull: false)
  final List<String> selectedBankCodes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncBankSettings &&
          other.banks == banks &&
          other.selectedBankCodes == selectedBankCodes;

  @override
  int get hashCode => banks.hashCode + selectedBankCodes.hashCode;

  factory SyncBankSettings.fromJson(Map<String, dynamic> json) =>
      _$SyncBankSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$SyncBankSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
