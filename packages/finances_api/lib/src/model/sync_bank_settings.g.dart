// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_bank_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SyncBankSettingsCWProxy {
  SyncBankSettings banks(List<SyncBank> banks);

  SyncBankSettings selectedBankCodes(List<String> selectedBankCodes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncBankSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncBankSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncBankSettings call({List<SyncBank> banks, List<String> selectedBankCodes});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSyncBankSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSyncBankSettings.copyWith.fieldName(...)`
class _$SyncBankSettingsCWProxyImpl implements _$SyncBankSettingsCWProxy {
  const _$SyncBankSettingsCWProxyImpl(this._value);

  final SyncBankSettings _value;

  @override
  SyncBankSettings banks(List<SyncBank> banks) => this(banks: banks);

  @override
  SyncBankSettings selectedBankCodes(List<String> selectedBankCodes) =>
      this(selectedBankCodes: selectedBankCodes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncBankSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncBankSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncBankSettings call({
    Object? banks = const $CopyWithPlaceholder(),
    Object? selectedBankCodes = const $CopyWithPlaceholder(),
  }) {
    return SyncBankSettings(
      banks: banks == const $CopyWithPlaceholder()
          ? _value.banks
          // ignore: cast_nullable_to_non_nullable
          : banks as List<SyncBank>,
      selectedBankCodes: selectedBankCodes == const $CopyWithPlaceholder()
          ? _value.selectedBankCodes
          // ignore: cast_nullable_to_non_nullable
          : selectedBankCodes as List<String>,
    );
  }
}

extension $SyncBankSettingsCopyWith on SyncBankSettings {
  /// Returns a callable class that can be used as follows: `instanceOfSyncBankSettings.copyWith(...)` or like so:`instanceOfSyncBankSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SyncBankSettingsCWProxy get copyWith => _$SyncBankSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBankSettings _$SyncBankSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SyncBankSettings', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['banks', 'selectedBankCodes']);
      final val = SyncBankSettings(
        banks: $checkedConvert(
          'banks',
          (v) => (v as List<dynamic>)
              .map((e) => SyncBank.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        selectedBankCodes: $checkedConvert(
          'selectedBankCodes',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SyncBankSettingsToJson(SyncBankSettings instance) =>
    <String, dynamic>{
      'banks': instance.banks.map((e) => e.toJson()).toList(),
      'selectedBankCodes': instance.selectedBankCodes,
    };
