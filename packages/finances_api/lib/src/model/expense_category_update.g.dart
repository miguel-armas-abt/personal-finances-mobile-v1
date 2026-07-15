// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryUpdateCWProxy {
  ExpenseCategoryUpdate name(String name);

  ExpenseCategoryUpdate icon(String? icon);

  ExpenseCategoryUpdate currency(String? currency);

  ExpenseCategoryUpdate limit(String limit);

  ExpenseCategoryUpdate recipientPatterns(
    List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns,
  );

  ExpenseCategoryUpdate matching(ExpenseCategoryMatch? matching);

  ExpenseCategoryUpdate updateExistingExpenses(bool? updateExistingExpenses);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryUpdate call({
    String name,
    String? icon,
    String? currency,
    String limit,
    List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns,
    ExpenseCategoryMatch? matching,
    bool? updateExistingExpenses,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryUpdate.copyWith.fieldName(...)`
class _$ExpenseCategoryUpdateCWProxyImpl
    implements _$ExpenseCategoryUpdateCWProxy {
  const _$ExpenseCategoryUpdateCWProxyImpl(this._value);

  final ExpenseCategoryUpdate _value;

  @override
  ExpenseCategoryUpdate name(String name) => this(name: name);

  @override
  ExpenseCategoryUpdate icon(String? icon) => this(icon: icon);

  @override
  ExpenseCategoryUpdate currency(String? currency) => this(currency: currency);

  @override
  ExpenseCategoryUpdate limit(String limit) => this(limit: limit);

  @override
  ExpenseCategoryUpdate recipientPatterns(
    List<ExpenseCategoryRecipientPatternRequest>? recipientPatterns,
  ) => this(recipientPatterns: recipientPatterns);

  @override
  ExpenseCategoryUpdate matching(ExpenseCategoryMatch? matching) =>
      this(matching: matching);

  @override
  ExpenseCategoryUpdate updateExistingExpenses(bool? updateExistingExpenses) =>
      this(updateExistingExpenses: updateExistingExpenses);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryUpdate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? icon = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? limit = const $CopyWithPlaceholder(),
    Object? recipientPatterns = const $CopyWithPlaceholder(),
    Object? matching = const $CopyWithPlaceholder(),
    Object? updateExistingExpenses = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryUpdate(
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
      updateExistingExpenses:
          updateExistingExpenses == const $CopyWithPlaceholder()
          ? _value.updateExistingExpenses
          // ignore: cast_nullable_to_non_nullable
          : updateExistingExpenses as bool?,
    );
  }
}

extension $ExpenseCategoryUpdateCopyWith on ExpenseCategoryUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryUpdate.copyWith(...)` or like so:`instanceOfExpenseCategoryUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryUpdateCWProxy get copyWith =>
      _$ExpenseCategoryUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryUpdate _$ExpenseCategoryUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategoryUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'limit']);
  final val = ExpenseCategoryUpdate(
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
    updateExistingExpenses: $checkedConvert(
      'updateExistingExpenses',
      (v) => v as bool? ?? true,
    ),
  );
  return val;
});

Map<String, dynamic> _$ExpenseCategoryUpdateToJson(
  ExpenseCategoryUpdate instance,
) => <String, dynamic>{
  'name': instance.name,
  'icon': ?instance.icon,
  'currency': ?instance.currency,
  'limit': instance.limit,
  'recipientPatterns': ?instance.recipientPatterns
      ?.map((e) => e.toJson())
      .toList(),
  'matching': ?instance.matching?.toJson(),
  'updateExistingExpenses': ?instance.updateExistingExpenses,
};
