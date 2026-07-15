// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_save_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseSaveDetailCWProxy {
  ExpenseSaveDetail categoryId(String? categoryId);

  ExpenseSaveDetail comments(String? comments);

  ExpenseSaveDetail recipient(String? recipient);

  ExpenseSaveDetail source_(String source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseSaveDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseSaveDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseSaveDetail call({
    String? categoryId,
    String? comments,
    String? recipient,
    String source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseSaveDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseSaveDetail.copyWith.fieldName(...)`
class _$ExpenseSaveDetailCWProxyImpl implements _$ExpenseSaveDetailCWProxy {
  const _$ExpenseSaveDetailCWProxyImpl(this._value);

  final ExpenseSaveDetail _value;

  @override
  ExpenseSaveDetail categoryId(String? categoryId) =>
      this(categoryId: categoryId);

  @override
  ExpenseSaveDetail comments(String? comments) => this(comments: comments);

  @override
  ExpenseSaveDetail recipient(String? recipient) => this(recipient: recipient);

  @override
  ExpenseSaveDetail source_(String source_) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseSaveDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseSaveDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseSaveDetail call({
    Object? categoryId = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
    Object? recipient = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return ExpenseSaveDetail(
      categoryId: categoryId == const $CopyWithPlaceholder()
          ? _value.categoryId
          // ignore: cast_nullable_to_non_nullable
          : categoryId as String?,
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String?,
      recipient: recipient == const $CopyWithPlaceholder()
          ? _value.recipient
          // ignore: cast_nullable_to_non_nullable
          : recipient as String?,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as String,
    );
  }
}

extension $ExpenseSaveDetailCopyWith on ExpenseSaveDetail {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseSaveDetail.copyWith(...)` or like so:`instanceOfExpenseSaveDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseSaveDetailCWProxy get copyWith =>
      _$ExpenseSaveDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseSaveDetail _$ExpenseSaveDetailFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExpenseSaveDetail', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['source']);
      final val = ExpenseSaveDetail(
        categoryId: $checkedConvert('categoryId', (v) => v as String?),
        comments: $checkedConvert('comments', (v) => v as String?),
        recipient: $checkedConvert('recipient', (v) => v as String?),
        source_: $checkedConvert('source', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$ExpenseSaveDetailToJson(ExpenseSaveDetail instance) =>
    <String, dynamic>{
      'categoryId': ?instance.categoryId,
      'comments': ?instance.comments,
      'recipient': ?instance.recipient,
      'source': instance.source_,
    };
