// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_response_source.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseResponseSourceCWProxy {
  ExpenseResponseSource code(String code);

  ExpenseResponseSource shortDescription(String shortDescription);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseResponseSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseResponseSource(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseResponseSource call({String code, String shortDescription});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseResponseSource.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseResponseSource.copyWith.fieldName(...)`
class _$ExpenseResponseSourceCWProxyImpl
    implements _$ExpenseResponseSourceCWProxy {
  const _$ExpenseResponseSourceCWProxyImpl(this._value);

  final ExpenseResponseSource _value;

  @override
  ExpenseResponseSource code(String code) => this(code: code);

  @override
  ExpenseResponseSource shortDescription(String shortDescription) =>
      this(shortDescription: shortDescription);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseResponseSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseResponseSource(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseResponseSource call({
    Object? code = const $CopyWithPlaceholder(),
    Object? shortDescription = const $CopyWithPlaceholder(),
  }) {
    return ExpenseResponseSource(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      shortDescription: shortDescription == const $CopyWithPlaceholder()
          ? _value.shortDescription
          // ignore: cast_nullable_to_non_nullable
          : shortDescription as String,
    );
  }
}

extension $ExpenseResponseSourceCopyWith on ExpenseResponseSource {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseResponseSource.copyWith(...)` or like so:`instanceOfExpenseResponseSource.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseResponseSourceCWProxy get copyWith =>
      _$ExpenseResponseSourceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseResponseSource _$ExpenseResponseSourceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseResponseSource', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['code', 'shortDescription']);
  final val = ExpenseResponseSource(
    code: $checkedConvert('code', (v) => v as String),
    shortDescription: $checkedConvert('shortDescription', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ExpenseResponseSourceToJson(
  ExpenseResponseSource instance,
) => <String, dynamic>{
  'code': instance.code,
  'shortDescription': instance.shortDescription,
};
