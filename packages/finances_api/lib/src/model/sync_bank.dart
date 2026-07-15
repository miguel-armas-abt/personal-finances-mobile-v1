//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sync_bank.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SyncBank {
  /// Returns a new [SyncBank] instance.
  SyncBank({required this.code, required this.name});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncBank && other.code == code && other.name == name;

  @override
  int get hashCode => code.hashCode + name.hashCode;

  factory SyncBank.fromJson(Map<String, dynamic> json) =>
      _$SyncBankFromJson(json);

  Map<String, dynamic> toJson() => _$SyncBankToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
