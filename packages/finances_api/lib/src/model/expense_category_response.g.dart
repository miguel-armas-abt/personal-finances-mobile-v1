// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExpenseCategoryResponseCWProxy {
  ExpenseCategoryResponse id(String? id);

  ExpenseCategoryResponse name(String? name);

  ExpenseCategoryResponse icon(ExpenseCategoryIcon? icon);

  ExpenseCategoryResponse currency(ExpenseCategoryCurrency? currency);

  ExpenseCategoryResponse limit(ExpenseCategoryLimit? limit);

  ExpenseCategoryResponse budgetPeriod(
    ExpenseCategoryBudgetPeriod? budgetPeriod,
  );

  ExpenseCategoryResponse budgetStart(DateTime? budgetStart);

  ExpenseCategoryResponse budgetEndExclusive(DateTime? budgetEndExclusive);

  ExpenseCategoryResponse recipientPatterns(
    List<ExpenseCategoryRecipientPatternResponse>? recipientPatterns,
  );

  ExpenseCategoryResponse matching(ExpenseCategoryMatch? matching);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryResponse call({
    String? id,
    String? name,
    ExpenseCategoryIcon? icon,
    ExpenseCategoryCurrency? currency,
    ExpenseCategoryLimit? limit,
    ExpenseCategoryBudgetPeriod? budgetPeriod,
    DateTime? budgetStart,
    DateTime? budgetEndExclusive,
    List<ExpenseCategoryRecipientPatternResponse>? recipientPatterns,
    ExpenseCategoryMatch? matching,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExpenseCategoryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExpenseCategoryResponse.copyWith.fieldName(...)`
class _$ExpenseCategoryResponseCWProxyImpl
    implements _$ExpenseCategoryResponseCWProxy {
  const _$ExpenseCategoryResponseCWProxyImpl(this._value);

  final ExpenseCategoryResponse _value;

  @override
  ExpenseCategoryResponse id(String? id) => this(id: id);

  @override
  ExpenseCategoryResponse name(String? name) => this(name: name);

  @override
  ExpenseCategoryResponse icon(ExpenseCategoryIcon? icon) => this(icon: icon);

  @override
  ExpenseCategoryResponse currency(ExpenseCategoryCurrency? currency) =>
      this(currency: currency);

  @override
  ExpenseCategoryResponse limit(ExpenseCategoryLimit? limit) =>
      this(limit: limit);

  @override
  ExpenseCategoryResponse budgetPeriod(
    ExpenseCategoryBudgetPeriod? budgetPeriod,
  ) => this(budgetPeriod: budgetPeriod);

  @override
  ExpenseCategoryResponse budgetStart(DateTime? budgetStart) =>
      this(budgetStart: budgetStart);

  @override
  ExpenseCategoryResponse budgetEndExclusive(DateTime? budgetEndExclusive) =>
      this(budgetEndExclusive: budgetEndExclusive);

  @override
  ExpenseCategoryResponse recipientPatterns(
    List<ExpenseCategoryRecipientPatternResponse>? recipientPatterns,
  ) => this(recipientPatterns: recipientPatterns);

  @override
  ExpenseCategoryResponse matching(ExpenseCategoryMatch? matching) =>
      this(matching: matching);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExpenseCategoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExpenseCategoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ExpenseCategoryResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? icon = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? limit = const $CopyWithPlaceholder(),
    Object? budgetPeriod = const $CopyWithPlaceholder(),
    Object? budgetStart = const $CopyWithPlaceholder(),
    Object? budgetEndExclusive = const $CopyWithPlaceholder(),
    Object? recipientPatterns = const $CopyWithPlaceholder(),
    Object? matching = const $CopyWithPlaceholder(),
  }) {
    return ExpenseCategoryResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      icon: icon == const $CopyWithPlaceholder()
          ? _value.icon
          // ignore: cast_nullable_to_non_nullable
          : icon as ExpenseCategoryIcon?,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as ExpenseCategoryCurrency?,
      limit: limit == const $CopyWithPlaceholder()
          ? _value.limit
          // ignore: cast_nullable_to_non_nullable
          : limit as ExpenseCategoryLimit?,
      budgetPeriod: budgetPeriod == const $CopyWithPlaceholder()
          ? _value.budgetPeriod
          // ignore: cast_nullable_to_non_nullable
          : budgetPeriod as ExpenseCategoryBudgetPeriod?,
      budgetStart: budgetStart == const $CopyWithPlaceholder()
          ? _value.budgetStart
          // ignore: cast_nullable_to_non_nullable
          : budgetStart as DateTime?,
      budgetEndExclusive: budgetEndExclusive == const $CopyWithPlaceholder()
          ? _value.budgetEndExclusive
          // ignore: cast_nullable_to_non_nullable
          : budgetEndExclusive as DateTime?,
      recipientPatterns: recipientPatterns == const $CopyWithPlaceholder()
          ? _value.recipientPatterns
          // ignore: cast_nullable_to_non_nullable
          : recipientPatterns as List<ExpenseCategoryRecipientPatternResponse>?,
      matching: matching == const $CopyWithPlaceholder()
          ? _value.matching
          // ignore: cast_nullable_to_non_nullable
          : matching as ExpenseCategoryMatch?,
    );
  }
}

extension $ExpenseCategoryResponseCopyWith on ExpenseCategoryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfExpenseCategoryResponse.copyWith(...)` or like so:`instanceOfExpenseCategoryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExpenseCategoryResponseCWProxy get copyWith =>
      _$ExpenseCategoryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryResponse _$ExpenseCategoryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExpenseCategoryResponse', json, ($checkedConvert) {
  final val = ExpenseCategoryResponse(
    id: $checkedConvert('id', (v) => v as String?),
    name: $checkedConvert('name', (v) => v as String?),
    icon: $checkedConvert(
      'icon',
      (v) => v == null
          ? null
          : ExpenseCategoryIcon.fromJson(v as Map<String, dynamic>),
    ),
    currency: $checkedConvert(
      'currency',
      (v) => v == null
          ? null
          : ExpenseCategoryCurrency.fromJson(v as Map<String, dynamic>),
    ),
    limit: $checkedConvert(
      'limit',
      (v) => v == null
          ? null
          : ExpenseCategoryLimit.fromJson(v as Map<String, dynamic>),
    ),
    budgetPeriod: $checkedConvert(
      'budgetPeriod',
      (v) => $enumDecodeNullable(_$ExpenseCategoryBudgetPeriodEnumMap, v),
    ),
    budgetStart: $checkedConvert(
      'budgetStart',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    budgetEndExclusive: $checkedConvert(
      'budgetEndExclusive',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    recipientPatterns: $checkedConvert(
      'recipientPatterns',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => ExpenseCategoryRecipientPatternResponse.fromJson(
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

Map<String, dynamic> _$ExpenseCategoryResponseToJson(
  ExpenseCategoryResponse instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'icon': ?instance.icon?.toJson(),
  'currency': ?instance.currency?.toJson(),
  'limit': ?instance.limit?.toJson(),
  'budgetPeriod': ?_$ExpenseCategoryBudgetPeriodEnumMap[instance.budgetPeriod],
  'budgetStart': ?instance.budgetStart?.toIso8601String(),
  'budgetEndExclusive': ?instance.budgetEndExclusive?.toIso8601String(),
  'recipientPatterns': ?instance.recipientPatterns
      ?.map((e) => e.toJson())
      .toList(),
  'matching': ?instance.matching?.toJson(),
};

const _$ExpenseCategoryBudgetPeriodEnumMap = {
  ExpenseCategoryBudgetPeriod.MONTHLY: 'MONTHLY',
  ExpenseCategoryBudgetPeriod.ANNUAL: 'ANNUAL',
};
