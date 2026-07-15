//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_preferences_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserPreferencesUpdate {
  /// Returns a new [UserPreferencesUpdate] instance.
  UserPreferencesUpdate({this.timeZone, this.currency, this.language});

  /// Identificador de zona horaria IANA. UTC también es válido.
  @JsonKey(name: r'timeZone', required: false, includeIfNull: false)
  final String? timeZone;

  /// Código de moneda del gasto. UNKNOWN indica que no se pudo inferir.
  @JsonKey(name: r'currency', required: false, includeIfNull: false)
  final String? currency;

  @JsonKey(name: r'language', required: false, includeIfNull: false)
  final String? language;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPreferencesUpdate &&
          other.timeZone == timeZone &&
          other.currency == currency &&
          other.language == language;

  @override
  int get hashCode => timeZone.hashCode + currency.hashCode + language.hashCode;

  factory UserPreferencesUpdate.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
