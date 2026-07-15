// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_update_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IncomeUpdateDetailCWProxy {
  IncomeUpdateDetail comments(String comments);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeUpdateDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeUpdateDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeUpdateDetail call({String comments});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIncomeUpdateDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIncomeUpdateDetail.copyWith.fieldName(...)`
class _$IncomeUpdateDetailCWProxyImpl implements _$IncomeUpdateDetailCWProxy {
  const _$IncomeUpdateDetailCWProxyImpl(this._value);

  final IncomeUpdateDetail _value;

  @override
  IncomeUpdateDetail comments(String comments) => this(comments: comments);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeUpdateDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeUpdateDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeUpdateDetail call({Object? comments = const $CopyWithPlaceholder()}) {
    return IncomeUpdateDetail(
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String,
    );
  }
}

extension $IncomeUpdateDetailCopyWith on IncomeUpdateDetail {
  /// Returns a callable class that can be used as follows: `instanceOfIncomeUpdateDetail.copyWith(...)` or like so:`instanceOfIncomeUpdateDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IncomeUpdateDetailCWProxy get copyWith =>
      _$IncomeUpdateDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IncomeUpdateDetail _$IncomeUpdateDetailFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IncomeUpdateDetail', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['comments']);
      final val = IncomeUpdateDetail(
        comments: $checkedConvert('comments', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$IncomeUpdateDetailToJson(IncomeUpdateDetail instance) =>
    <String, dynamic>{'comments': instance.comments};
