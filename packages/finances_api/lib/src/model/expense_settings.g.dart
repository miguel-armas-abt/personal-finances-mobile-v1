// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseSettingsCWProxy {
  ExpenseSettings categories(ExpenseCategorySettings categories);

  ExpenseSettings sync_(ExpenseSyncSettings sync_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseSettings call({
    ExpenseCategorySettings categories,
    ExpenseSyncSettings sync_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseSettings.copyWith.fieldName(...)`
class _$ExpenseSettingsCWProxyImpl implements _$ExpenseSettingsCWProxy {
  const _$ExpenseSettingsCWProxyImpl(this._value);

  final ExpenseSettings _value;

  @override
  ExpenseSettings categories(ExpenseCategorySettings categories) =>
      this(categories: categories);

  @override
  ExpenseSettings sync_(ExpenseSyncSettings sync_) => this(sync_: sync_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseSettings call({
    Object? categories = const $CopyWithPlaceholder(),
    Object? sync_ = const $CopyWithPlaceholder(),
  }) {
    return ExpenseSettings(
      categories: categories == const $CopyWithPlaceholder()
          ? _value.categories
          // ignore: cast_nullable_to_non_nullable
          : categories as ExpenseCategorySettings,
      sync_: sync_ == const $CopyWithPlaceholder()
          ? _value.sync_
          // ignore: cast_nullable_to_non_nullable
          : sync_ as ExpenseSyncSettings,
    );
  }
}

extension $ExpenseSettingsCopyWith on ExpenseSettings {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseSettings.copyWith(...)` or like so:`instanceOfExpenseSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseSettingsCWProxy get copyWith => _$ExpenseSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseSettings _$ExpenseSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExpenseSettings', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['categories', 'sync']);
      final val = ExpenseSettings(
        categories: $checkedConvert(
          'categories',
          (v) => ExpenseCategorySettings.fromJson(v as Map<String, dynamic>),
        ),
        sync_: $checkedConvert(
          'sync',
          (v) => ExpenseSyncSettings.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    }, fieldKeyMap: const {'sync_': 'sync'});

Map<String, dynamic> _$ExpenseSettingsToJson(ExpenseSettings instance) =>
    <String, dynamic>{
      'categories': instance.categories.toJson(),
      'sync': instance.sync_.toJson(),
    };
