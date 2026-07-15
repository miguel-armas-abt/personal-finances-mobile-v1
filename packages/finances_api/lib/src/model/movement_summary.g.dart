// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementSummaryCWProxy {
  MovementSummary expenses(MovementDirectionSummary expenses);

  MovementSummary incomes(MovementDirectionSummary incomes);

  MovementSummary netDays(List<DailyMovementTotalDto> netDays);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementSummary call({
    MovementDirectionSummary expenses,
    MovementDirectionSummary incomes,
    List<DailyMovementTotalDto> netDays,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementSummary.copyWith.fieldName(...)`
class _$MovementSummaryCWProxyImpl implements _$MovementSummaryCWProxy {
  const _$MovementSummaryCWProxyImpl(this._value);

  final MovementSummary _value;

  @override
  MovementSummary expenses(MovementDirectionSummary expenses) =>
      this(expenses: expenses);

  @override
  MovementSummary incomes(MovementDirectionSummary incomes) =>
      this(incomes: incomes);

  @override
  MovementSummary netDays(List<DailyMovementTotalDto> netDays) =>
      this(netDays: netDays);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementSummary call({
    Object? expenses = const $CopyWithPlaceholder(),
    Object? incomes = const $CopyWithPlaceholder(),
    Object? netDays = const $CopyWithPlaceholder(),
  }) {
    return MovementSummary(
      expenses: expenses == const $CopyWithPlaceholder()
          ? _value.expenses
          // ignore: cast_nullable_to_non_nullable
          : expenses as MovementDirectionSummary,
      incomes: incomes == const $CopyWithPlaceholder()
          ? _value.incomes
          // ignore: cast_nullable_to_non_nullable
          : incomes as MovementDirectionSummary,
      netDays: netDays == const $CopyWithPlaceholder()
          ? _value.netDays
          // ignore: cast_nullable_to_non_nullable
          : netDays as List<DailyMovementTotalDto>,
    );
  }
}

extension $MovementSummaryCopyWith on MovementSummary {
  /// Returns a callable class that can be used as follows: `instanceOfMovementSummary.copyWith(...)` or like so:`instanceOfMovementSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementSummaryCWProxy get copyWith => _$MovementSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementSummary _$MovementSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MovementSummary', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['expenses', 'incomes', 'netDays']);
      final val = MovementSummary(
        expenses: $checkedConvert(
          'expenses',
          (v) => MovementDirectionSummary.fromJson(v as Map<String, dynamic>),
        ),
        incomes: $checkedConvert(
          'incomes',
          (v) => MovementDirectionSummary.fromJson(v as Map<String, dynamic>),
        ),
        netDays: $checkedConvert(
          'netDays',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    DailyMovementTotalDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MovementSummaryToJson(MovementSummary instance) =>
    <String, dynamic>{
      'expenses': instance.expenses.toJson(),
      'incomes': instance.incomes.toJson(),
      'netDays': instance.netDays.map((e) => e.toJson()).toList(),
    };
