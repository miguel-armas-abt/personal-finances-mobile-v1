// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryCreateCWProxy {
  ExpenseCategoryCreate name(String name);

  ExpenseCategoryCreate icon(String? icon);

  ExpenseCategoryCreate currency(String? currency);

  ExpenseCategoryCreate limit(String limit);

  ExpenseCategoryCreate recipientPatterns(
    List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns,
  );

  ExpenseCategoryCreate matching(ExpenseCategoryMatch? matching);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryCreate call({
    String name,
    String? icon,
    String? currency,
    String limit,
    List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns,
    ExpenseCategoryMatch? matching,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryCreate.copyWith.fieldName(...)`
class _$ExpenseCategoryCreateCWProxyImpl
    implements _$ExpenseCategoryCreateCWProxy {
  const _$ExpenseCategoryCreateCWProxyImpl(this._value);

  final ExpenseCategoryCreate _value;

  @override
  ExpenseCategoryCreate name(String name) => this(name: name);

  @override
  ExpenseCategoryCreate icon(String? icon) => this(icon: icon);

  @override
  ExpenseCategoryCreate currency(String? currency) => this(currency: currency);

  @override
  ExpenseCategoryCreate limit(String limit) => this(limit: limit);

  @override
  ExpenseCategoryCreate recipientPatterns(
    List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns,
  ) => this(recipientPatterns: recipientPatterns);

  @override
  ExpenseCategoryCreate matching(ExpenseCategoryMatch? matching) =>
      this(matching: matching);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryCreate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? icon = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? limit = const $CopyWithPlaceholder(),
    Object? recipientPatterns = const $CopyWithPlaceholder(),
    Object? matching = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryCreate(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      icon: icon == const $CopyWithPlaceholder()
          ? _value.icon
          // ignore: cast_nullable_to_non_nullable
          : icon as String?,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String?,
      limit: limit == const $CopyWithPlaceholder()
          ? _value.limit
          // ignore: cast_nullable_to_non_nullable
          : limit as String,
      recipientPatterns: recipientPatterns == const $CopyWithPlaceholder()
          ? _value.recipientPatterns
          // ignore: cast_nullable_to_non_nullable
          : recipientPatterns as List<ExpenseCategoryRecipientPatternRequest>?,
      matching: matching == const $CopyWithPlaceholder()
          ? _value.matching
          // ignore: cast_nullable_to_non_nullable
          : matching as ExpenseCategoryMatch?,
    );
  }
}

extension $ExpenseCategoryCreateCopyWith on ExpenseCategoryCreate {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryCreate.copyWith(...)` or like so:`instanceOfExpenseCategoryCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryCreateCWProxy get copyWith =>
      _$ExpenseCategoryCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryCreate _$ExpenseCategoryCreateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategoryCreate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'limit']);
  final val = ExpenseCategoryCreate(
    name: $checkedConvert('name', (v) => v as String),
    icon: $checkedConvert('icon', (v) => v as String?),
    currency: $checkedConvert('currency', (v) => v as String?),
    limit: $checkedConvert('limit', (v) => v as String),
    recipientPatterns: $checkedConvert(
      'recipientPatterns',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => ExpenseCategoryRecipientPatternRequest.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    matching: $checkedConvert(
      'matching',
      (v) => v == null
          ? null
          : ExpenseCategoryMatch.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ExpenseCategoryCreateToJson(
  ExpenseCategoryCreate instance,
) => <String, dynamic>{
  'name': instance.name,
  'icon': ?instance.icon,
  'currency': ?instance.currency,
  'limit': instance.limit,
  'recipientPatterns': ?instance.recipientPatterns
      ?.map((e) => e.toJson())
      .toList(),
  'matching': ?instance.matching?.toJson(),
};
