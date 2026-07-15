// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_finances_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PersonalFinancesSettingsCWProxy {
  PersonalFinancesSettings expenses(ExpenseSettings expenses);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PersonalFinancesSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PersonalFinancesSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  PersonalFinancesSettings call({ExpenseSettings expenses});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPersonalFinancesSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPersonalFinancesSettings.copyWith.fieldName(...)`
class _$PersonalFinancesSettingsCWProxyImpl
    implements _$PersonalFinancesSettingsCWProxy {
  const _$PersonalFinancesSettingsCWProxyImpl(this._value);

  final PersonalFinancesSettings _value;

  @override
  PersonalFinancesSettings expenses(ExpenseSettings expenses) =>
      this(expenses: expenses);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PersonalFinancesSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PersonalFinancesSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  PersonalFinancesSettings call({
    Object? expenses = const $CopyWithPlaceholder(),
  }) {
    return PersonalFinancesSettings(
      expenses: expenses == const $CopyWithPlaceholder()
          ? _value.expenses
          // ignore: cast_nullable_to_non_nullable
          : expenses as ExpenseSettings,
    );
  }
}

extension $PersonalFinancesSettingsCopyWith on PersonalFinancesSettings {
  /// Returns a callable class that can be used as follows: `instanceOfPersonalFinancesSettings.copyWith(...)` or like so:`instanceOfPersonalFinancesSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PersonalFinancesSettingsCWProxy get copyWith =>
      _$PersonalFinancesSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonalFinancesSettings _$PersonalFinancesSettingsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PersonalFinancesSettings', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['expenses']);
  final val = PersonalFinancesSettings(
    expenses: $checkedConvert(
      'expenses',
      (v) => ExpenseSettings.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$PersonalFinancesSettingsToJson(
  PersonalFinancesSettings instance,
) => <String, dynamic>{'expenses': instance.expenses.toJson()};
