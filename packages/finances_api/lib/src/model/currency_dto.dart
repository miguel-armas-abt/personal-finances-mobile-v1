//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'currency_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CurrencyDto {
  /// Returns a new [CurrencyDto] instance.
  CurrencyDto({
    required this.code,

    required this.symbol,

    required this.name,

    required this.decimalPrecision,

    required this.enabled,

    required this.default_,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'symbol', required: true, includeIfNull: false)
  final String symbol;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  // minimum: 0
  // maximum: 4
  @JsonKey(name: r'decimalPrecision', required: true, includeIfNull: false)
  final int decimalPrecision;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'default', required: true, includeIfNull: false)
  final bool default_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyDto &&
          other.code == code &&
          other.symbol == symbol &&
          other.name == name &&
          other.decimalPrecision == decimalPrecision &&
          other.enabled == enabled &&
          other.default_ == default_;

  @override
  int get hashCode =>
      code.hashCode +
      symbol.hashCode +
      name.hashCode +
      decimalPrecision.hashCode +
      enabled.hashCode +
      default_.hashCode;

  factory CurrencyDto.fromJson(Map<String, dynamic> json) =>
      _$CurrencyDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CurrencyDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
