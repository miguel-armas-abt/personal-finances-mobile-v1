// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UserPreferencesCWProxy {
  UserPreferences timeZone(String timeZone);

  UserPreferences currency(String? currency);

  UserPreferences language(String? language);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserPreferences(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserPreferences(...).copyWith(id: 12, name: "My name")
  /// ````
  UserPreferences call({String timeZone, String? currency, String? language});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUserPreferences.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUserPreferences.copyWith.fieldName(...)`
class _$UserPreferencesCWProxyImpl implements _$UserPreferencesCWProxy {
  const _$UserPreferencesCWProxyImpl(this._value);

  final UserPreferences _value;

  @override
  UserPreferences timeZone(String timeZone) => this(timeZone: timeZone);

  @override
  UserPreferences currency(String? currency) => this(currency: currency);

  @override
  UserPreferences language(String? language) => this(language: language);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserPreferences(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserPreferences(...).copyWith(id: 12, name: "My name")
  /// ````
  UserPreferences call({
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
  }) {
    return UserPreferences(
      timeZone: timeZone == const $CopyWithPlaceholder()
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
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

extension $UserPreferencesCopyWith on UserPreferences {
  /// Returns a callable class that can be used as follows: `instanceOfUserPreferences.copyWith(...)` or like so:`instanceOfUserPreferences.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UserPreferencesCWProxy get copyWith => _$UserPreferencesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UserPreferences', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['timeZone']);
      final val = UserPreferences(
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String?),
        language: $checkedConvert('language', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$UserPreferencesToJson(UserPreferences instance) =>
    <String, dynamic>{
      'timeZone': instance.timeZone,
      'currency': ?instance.currency,
      'language': ?instance.language,
    };
