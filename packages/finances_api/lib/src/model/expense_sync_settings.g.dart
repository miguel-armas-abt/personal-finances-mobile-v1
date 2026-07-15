// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_sync_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseSyncSettingsCWProxy {
  ExpenseSyncSettings initialCheckpointLookbackDays(
    int initialCheckpointLookbackDays,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseSyncSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseSyncSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseSyncSettings call({int initialCheckpointLookbackDays});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseSyncSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseSyncSettings.copyWith.fieldName(...)`
class _$ExpenseSyncSettingsCWProxyImpl implements _$ExpenseSyncSettingsCWProxy {
  const _$ExpenseSyncSettingsCWProxyImpl(this._value);

  final ExpenseSyncSettings _value;

  @override
  ExpenseSyncSettings initialCheckpointLookbackDays(
    int initialCheckpointLookbackDays,
  ) => this(initialCheckpointLookbackDays: initialCheckpointLookbackDays);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseSyncSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseSyncSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseSyncSettings call({
    Object? initialCheckpointLookbackDays = const $CopyWithPlaceholder(),
  }) {
    return ExpenseSyncSettings(
      initialCheckpointLookbackDays:
          initialCheckpointLookbackDays == const $CopyWithPlaceholder()
          ? _value.initialCheckpointLookbackDays
          // ignore: cast_nullable_to_non_nullable
          : initialCheckpointLookbackDays as int,
    );
  }
}

extension $ExpenseSyncSettingsCopyWith on ExpenseSyncSettings {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseSyncSettings.copyWith(...)` or like so:`instanceOfExpenseSyncSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseSyncSettingsCWProxy get copyWith =>
      _$ExpenseSyncSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseSyncSettings _$ExpenseSyncSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExpenseSyncSettings', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['initialCheckpointLookbackDays']);
      final val = ExpenseSyncSettings(
        initialCheckpointLookbackDays: $checkedConvert(
          'initialCheckpointLookbackDays',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ExpenseSyncSettingsToJson(
  ExpenseSyncSettings instance,
) => <String, dynamic>{
  'initialCheckpointLookbackDays': instance.initialCheckpointLookbackDays,
};
