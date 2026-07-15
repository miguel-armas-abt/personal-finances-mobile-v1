// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_bank.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SyncBankCWProxy {
  SyncBank code(String code);

  SyncBank name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncBank(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncBank(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncBank call({String code, String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSyncBank.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSyncBank.copyWith.fieldName(...)`
class _$SyncBankCWProxyImpl implements _$SyncBankCWProxy {
  const _$SyncBankCWProxyImpl(this._value);

  final SyncBank _value;

  @override
  SyncBank code(String code) => this(code: code);

  @override
  SyncBank name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncBank(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncBank(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncBank call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return SyncBank(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $SyncBankCopyWith on SyncBank {
  /// Returns a callable class that can be used as follows: `instanceOfSyncBank.copyWith(...)` or like so:`instanceOfSyncBank.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SyncBankCWProxy get copyWith => _$SyncBankCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBank _$SyncBankFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SyncBank', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name']);
      final val = SyncBank(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SyncBankToJson(SyncBank instance) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
};
