// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_save_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IncomeSaveResponseCWProxy {
  IncomeSaveResponse incomeId(String incomeId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeSaveResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeSaveResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeSaveResponse call({String incomeId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIncomeSaveResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIncomeSaveResponse.copyWith.fieldName(...)`
class _$IncomeSaveResponseCWProxyImpl implements _$IncomeSaveResponseCWProxy {
  const _$IncomeSaveResponseCWProxyImpl(this._value);

  final IncomeSaveResponse _value;

  @override
  IncomeSaveResponse incomeId(String incomeId) => this(incomeId: incomeId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeSaveResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeSaveResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeSaveResponse call({Object? incomeId = const $CopyWithPlaceholder()}) {
    return IncomeSaveResponse(
      incomeId: incomeId == const $CopyWithPlaceholder()
          ? _value.incomeId
          // ignore: cast_nullable_to_non_nullable
          : incomeId as String,
    );
  }
}

extension $IncomeSaveResponseCopyWith on IncomeSaveResponse {
  /// Returns a callable class that can be used as follows: `instanceOfIncomeSaveResponse.copyWith(...)` or like so:`instanceOfIncomeSaveResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IncomeSaveResponseCWProxy get copyWith =>
      _$IncomeSaveResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IncomeSaveResponse _$IncomeSaveResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IncomeSaveResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['incomeId']);
      final val = IncomeSaveResponse(
        incomeId: $checkedConvert('incomeId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$IncomeSaveResponseToJson(IncomeSaveResponse instance) =>
    <String, dynamic>{'incomeId': instance.incomeId};
