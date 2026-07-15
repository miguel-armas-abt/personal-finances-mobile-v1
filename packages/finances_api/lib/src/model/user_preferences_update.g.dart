// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UserPreferencesUpdateCWProxy {
  UserPreferencesUpdate timeZone(String? timeZone);

  UserPreferencesUpdate currency(String? currency);

  UserPreferencesUpdate language(String? language);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserPreferencesUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserPreferencesUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  UserPreferencesUpdate call({
    String? timeZone,
    String? currency,
    String? language,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUserPreferencesUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUserPreferencesUpdate.copyWith.fieldName(...)`
class _$UserPreferencesUpdateCWProxyImpl
    implements _$UserPreferencesUpdateCWProxy {
  const _$UserPreferencesUpdateCWProxyImpl(this._value);

  final UserPreferencesUpdate _value;

  @override
  UserPreferencesUpdate timeZone(String? timeZone) => this(timeZone: timeZone);

  @override
  UserPreferencesUpdate currency(String? currency) => this(currency: currency);

  @override
  UserPreferencesUpdate language(String? language) => this(language: language);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserPreferencesUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserPreferencesUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  UserPreferencesUpdate call({
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
  }) {
    return UserPreferencesUpdate(
      timeZone: timeZone == const $CopyWithPlaceholder()
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String?,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String?,
      language: language == const $CopyWithPlaceholder()
          ? _value.language
          // ignore: cast_nullable_to_non_nullable
          : language as String?,
    );
  }
}

extension $UserPreferencesUpdateCopyWith on UserPreferencesUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfUserPreferencesUpdate.copyWith(...)` or like so:`instanceOfUserPreferencesUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UserPreferencesUpdateCWProxy get copyWith =>
      _$UserPreferencesUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPreferencesUpdate _$UserPreferencesUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UserPreferencesUpdate', json, ($checkedConvert) {
  final val = UserPreferencesUpdate(
    timeZone: $checkedConvert('timeZone', (v) => v as String?),
    currency: $checkedConvert('currency', (v) => v as String?),
    language: $checkedConvert('language', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$UserPreferencesUpdateToJson(
  UserPreferencesUpdate instance,
) => <String, dynamic>{
  'timeZone': ?instance.timeZone,
  'currency': ?instance.currency,
  'language': ?instance.language,
};
