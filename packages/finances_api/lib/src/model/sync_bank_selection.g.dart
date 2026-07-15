// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_bank_selection.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SyncBankSelectionCWProxy {
  SyncBankSelection selectedBankCodes(Set<String> selectedBankCodes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncBankSelection(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncBankSelection(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncBankSelection call({Set<String> selectedBankCodes});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSyncBankSelection.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSyncBankSelection.copyWith.fieldName(...)`
class _$SyncBankSelectionCWProxyImpl implements _$SyncBankSelectionCWProxy {
  const _$SyncBankSelectionCWProxyImpl(this._value);

  final SyncBankSelection _value;

  @override
  SyncBankSelection selectedBankCodes(Set<String> selectedBankCodes) =>
      this(selectedBankCodes: selectedBankCodes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncBankSelection(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncBankSelection(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncBankSelection call({
    Object? selectedBankCodes = const $CopyWithPlaceholder(),
  }) {
    return SyncBankSelection(
      selectedBankCodes: selectedBankCodes == const $CopyWithPlaceholder()
          ? _value.selectedBankCodes
          // ignore: cast_nullable_to_non_nullable
          : selectedBankCodes as Set<String>,
    );
  }
}

extension $SyncBankSelectionCopyWith on SyncBankSelection {
  /// Returns a callable class that can be used as follows: `instanceOfSyncBankSelection.copyWith(...)` or like so:`instanceOfSyncBankSelection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SyncBankSelectionCWProxy get copyWith =>
      _$SyncBankSelectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBankSelection _$SyncBankSelectionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SyncBankSelection', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['selectedBankCodes']);
      final val = SyncBankSelection(
        selectedBankCodes: $checkedConvert(
          'selectedBankCodes',
          (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SyncBankSelectionToJson(SyncBankSelection instance) =>
    <String, dynamic>{'selectedBankCodes': instance.selectedBankCodes.toList()};
