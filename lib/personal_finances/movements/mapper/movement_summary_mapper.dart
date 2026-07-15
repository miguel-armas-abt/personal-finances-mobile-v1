import 'package:finances_api/finances_api.dart' as api;
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/mapper/daily_movement_total_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';

MovementSummary mapMovementSummary(api.MovementSummary row) => MovementSummary(
  expenses: _mapDirection(requireValue(row.expenses, 'expense summary')),
  incomes: _mapDirection(requireValue(row.incomes, 'income summary')),
  netDays: mapDailyMovementTotals(row.netDays),
);

MovementDirectionSummary _mapDirection(api.MovementDirectionSummary row) =>
    MovementDirectionSummary(
      totalAmount: requireValue(row.totalAmount, 'total amount'),
      days: mapDailyMovementTotals(requireValue(row.days, 'daily totals')),
    );
