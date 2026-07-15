//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sync_bank_selection.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SyncBankSelection {
  /// Returns a new [SyncBankSelection] instance.
  SyncBankSelection({required this.selectedBankCodes});

  /// Una lista vacía pausa la sincronización de todos los bancos.
  @JsonKey(name: r'selectedBankCodes', required: true, includeIfNull: false)
  final Set<String> selectedBankCodes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncBankSelection &&
          other.selectedBankCodes == selectedBankCodes;

  @override
  int get hashCode => selectedBankCodes.hashCode;

  factory SyncBankSelection.fromJson(Map<String, dynamic> json) =>
      _$SyncBankSelectionFromJson(json);

  Map<String, dynamic> toJson() => _$SyncBankSelectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
