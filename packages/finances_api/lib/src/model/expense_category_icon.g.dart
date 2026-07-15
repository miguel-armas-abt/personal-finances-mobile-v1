// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_icon.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryIconCWProxy {
  ExpenseCategoryIcon name(String? name);

  ExpenseCategoryIcon color(String? color);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryIcon(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryIcon(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryIcon call({String? name, String? color});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryIcon.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryIcon.copyWith.fieldName(...)`
class _$ExpenseCategoryIconCWProxyImpl implements _$ExpenseCategoryIconCWProxy {
  const _$ExpenseCategoryIconCWProxyImpl(this._value);

  final ExpenseCategoryIcon _value;

  @override
  ExpenseCategoryIcon name(String? name) => this(name: name);

  @override
  ExpenseCategoryIcon color(String? color) => this(color: color);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryIcon(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryIcon(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryIcon call({
    Object? name = const $CopyWithPlaceholder(),
    Object? color = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryIcon(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      color: color == const $CopyWithPlaceholder()
          ? _value.color
          // ignore: cast_nullable_to_non_nullable
          : color as String?,
    );
  }
}

extension $ExpenseCategoryIconCopyWith on ExpenseCategoryIcon {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryIcon.copyWith(...)` or like so:`instanceOfExpenseCategoryIcon.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryIconCWProxy get copyWith =>
      _$ExpenseCategoryIconCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryIcon _$ExpenseCategoryIconFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExpenseCategoryIcon', json, ($checkedConvert) {
      final val = ExpenseCategoryIcon(
        name: $checkedConvert('name', (v) => v as String?),
        color: $checkedConvert('color', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ExpenseCategoryIconToJson(
  ExpenseCategoryIcon instance,
) => <String, dynamic>{'name': ?instance.name, 'color': ?instance.color};
