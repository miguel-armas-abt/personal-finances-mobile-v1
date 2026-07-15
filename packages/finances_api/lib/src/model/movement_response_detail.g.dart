// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_response_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementResponseDetailCWProxy {
  MovementResponseDetail categoryId(String? categoryId);

  MovementResponseDetail category(String? category);

  MovementResponseDetail comments(String? comments);

  MovementResponseDetail recipient(String? recipient);

  MovementResponseDetail source_(MovementResponseSource? source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseDetail call({
    String? categoryId,
    String? category,
    String? comments,
    String? recipient,
    MovementResponseSource? source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementResponseDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementResponseDetail.copyWith.fieldName(...)`
class _$MovementResponseDetailCWProxyImpl
    implements _$MovementResponseDetailCWProxy {
  const _$MovementResponseDetailCWProxyImpl(this._value);

  final MovementResponseDetail _value;

  @override
  MovementResponseDetail categoryId(String? categoryId) =>
      this(categoryId: categoryId);

  @override
  MovementResponseDetail category(String? category) => this(category: category);

  @override
  MovementResponseDetail comments(String? comments) => this(comments: comments);

  @override
  MovementResponseDetail recipient(String? recipient) =>
      this(recipient: recipient);

  @override
  MovementResponseDetail source_(MovementResponseSource? source_) =>
      this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementResponseDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementResponseDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementResponseDetail call({
    Object? categoryId = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
    Object? recipient = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return MovementResponseDetail(
      categoryId: categoryId == const $CopyWithPlaceholder()
          ? _value.categoryId
          // ignore: cast_nullable_to_non_nullable
          : categoryId as String?,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as String?,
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
          : source_ as MovementResponseSource?,
    );
  }
}

extension $MovementResponseDetailCopyWith on MovementResponseDetail {
  /// Returns a callable class that can be used as follows: `instanceOfMovementResponseDetail.copyWith(...)` or like so:`instanceOfMovementResponseDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementResponseDetailCWProxy get copyWith =>
      _$MovementResponseDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementResponseDetail _$MovementResponseDetailFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovementResponseDetail', json, ($checkedConvert) {
  final val = MovementResponseDetail(
    categoryId: $checkedConvert('categoryId', (v) => v as String?),
    category: $checkedConvert('category', (v) => v as String?),
    comments: $checkedConvert('comments', (v) => v as String?),
    recipient: $checkedConvert('recipient', (v) => v as String?),
    source_: $checkedConvert(
      'source',
      (v) => v == null
          ? null
          : MovementResponseSource.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$MovementResponseDetailToJson(
  MovementResponseDetail instance,
) => <String, dynamic>{
  'categoryId': ?instance.categoryId,
  'category': ?instance.category,
  'comments': ?instance.comments,
  'recipient': ?instance.recipient,
  'source': ?instance.source_?.toJson(),
};
