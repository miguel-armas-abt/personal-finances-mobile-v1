import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';

class MovementSummary {
  MovementSummary({
    required this.expenses,
    required this.incomes,
    required List<DailyMovementTotal> netDays,
  }) : netByDay = _indexDays(netDays);

  final MovementDirectionSummary expenses;
  final MovementDirectionSummary incomes;
  final Map<DateTime, DailyMovementTotal> netByDay;
}

class MovementDirectionSummary {
  MovementDirectionSummary({
    required this.totalAmount,
    required List<DailyMovementTotal> days,
  }) : byDay = _indexDays(days);

  final String totalAmount;
  final Map<DateTime, DailyMovementTotal> byDay;
}

Map<DateTime, DailyMovementTotal> _indexDays(List<DailyMovementTotal> days) =>
    Map.unmodifiable({
      for (final day in days)
        DateTime(day.date.year, day.date.month, day.date.day): day,
    });
