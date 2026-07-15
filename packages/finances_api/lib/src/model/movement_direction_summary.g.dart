// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movement_direction_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MovementDirectionSummaryCWProxy {
  MovementDirectionSummary totalAmount(String totalAmount);

  MovementDirectionSummary days(List<DailyMovementTotalDto> days);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementDirectionSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementDirectionSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementDirectionSummary call({
    String totalAmount,
    List<DailyMovementTotalDto> days,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMovementDirectionSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMovementDirectionSummary.copyWith.fieldName(...)`
class _$MovementDirectionSummaryCWProxyImpl
    implements _$MovementDirectionSummaryCWProxy {
  const _$MovementDirectionSummaryCWProxyImpl(this._value);

  final MovementDirectionSummary _value;

  @override
  MovementDirectionSummary totalAmount(String totalAmount) =>
      this(totalAmount: totalAmount);

  @override
  MovementDirectionSummary days(List<DailyMovementTotalDto> days) =>
      this(days: days);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MovementDirectionSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MovementDirectionSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  MovementDirectionSummary call({
    Object? totalAmount = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
  }) {
    return MovementDirectionSummary(
      totalAmount: totalAmount == const $CopyWithPlaceholder()
          ? _value.totalAmount
          // ignore: cast_nullable_to_non_nullable
          : totalAmount as String,
      days: days == const $CopyWithPlaceholder()
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as List<DailyMovementTotalDto>,
    );
  }
}

extension $MovementDirectionSummaryCopyWith on MovementDirectionSummary {
  /// Returns a callable class that can be used as follows: `instanceOfMovementDirectionSummary.copyWith(...)` or like so:`instanceOfMovementDirectionSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MovementDirectionSummaryCWProxy get copyWith =>
      _$MovementDirectionSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovementDirectionSummary _$MovementDirectionSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovementDirectionSummary', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['totalAmount', 'days']);
  final val = MovementDirectionSummary(
    totalAmount: $checkedConvert('totalAmount', (v) => v as String),
    days: $checkedConvert(
      'days',
      (v) => (v as List<dynamic>)
          .map((e) => DailyMovementTotalDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$MovementDirectionSummaryToJson(
  MovementDirectionSummary instance,
) => <String, dynamic>{
  'totalAmount': instance.totalAmount,
  'days': instance.days.map((e) => e.toJson()).toList(),
};
