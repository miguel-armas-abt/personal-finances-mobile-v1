// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_save_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IncomeSaveDetailCWProxy {
  IncomeSaveDetail comments(String? comments);

  IncomeSaveDetail source_(String source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeSaveDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeSaveDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeSaveDetail call({String? comments, String source_});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIncomeSaveDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIncomeSaveDetail.copyWith.fieldName(...)`
class _$IncomeSaveDetailCWProxyImpl implements _$IncomeSaveDetailCWProxy {
  const _$IncomeSaveDetailCWProxyImpl(this._value);

  final IncomeSaveDetail _value;

  @override
  IncomeSaveDetail comments(String? comments) => this(comments: comments);

  @override
  IncomeSaveDetail source_(String source_) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IncomeSaveDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IncomeSaveDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  IncomeSaveDetail call({
    Object? comments = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return IncomeSaveDetail(
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String?,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as String,
    );
  }
}

extension $IncomeSaveDetailCopyWith on IncomeSaveDetail {
  /// Returns a callable class that can be used as follows: `instanceOfIncomeSaveDetail.copyWith(...)` or like so:`instanceOfIncomeSaveDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IncomeSaveDetailCWProxy get copyWith => _$IncomeSaveDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IncomeSaveDetail _$IncomeSaveDetailFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IncomeSaveDetail', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['source']);
      final val = IncomeSaveDetail(
        comments: $checkedConvert('comments', (v) => v as String?),
        source_: $checkedConvert('source', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$IncomeSaveDetailToJson(IncomeSaveDetail instance) =>
    <String, dynamic>{
      'comments': ?instance.comments,
      'source': instance.source_,
    };
