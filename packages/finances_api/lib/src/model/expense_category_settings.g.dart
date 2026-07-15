// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategorySettingsCWProxy {
  ExpenseCategorySettings assignmentLookbackDays(int assignmentLookbackDays);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategorySettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategorySettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategorySettings call({int assignmentLookbackDays});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategorySettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategorySettings.copyWith.fieldName(...)`
class _$ExpenseCategorySettingsCWProxyImpl
    implements _$ExpenseCategorySettingsCWProxy {
  const _$ExpenseCategorySettingsCWProxyImpl(this._value);

  final ExpenseCategorySettings _value;

  @override
  ExpenseCategorySettings assignmentLookbackDays(int assignmentLookbackDays) =>
      this(assignmentLookbackDays: assignmentLookbackDays);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategorySettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategorySettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategorySettings call({
    Object? assignmentLookbackDays = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategorySettings(
      assignmentLookbackDays:
          assignmentLookbackDays == const $CopyWithPlaceholder()
          ? _value.assignmentLookbackDays
          // ignore: cast_nullable_to_non_nullable
          : assignmentLookbackDays as int,
    );
  }
}

extension $ExpenseCategorySettingsCopyWith on ExpenseCategorySettings {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategorySettings.copyWith(...)` or like so:`instanceOfExpenseCategorySettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategorySettingsCWProxy get copyWith =>
      _$ExpenseCategorySettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategorySettings _$ExpenseCategorySettingsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategorySettings', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['assignmentLookbackDays']);
  final val = ExpenseCategorySettings(
    assignmentLookbackDays: $checkedConvert(
      'assignmentLookbackDays',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ExpenseCategorySettingsToJson(
  ExpenseCategorySettings instance,
) => <String, dynamic>{
  'assignmentLookbackDays': instance.assignmentLookbackDays,
};
