import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';

List<DailyMovementTotal> mapDailyMovementTotals(
  List<DailyMovementTotalDto> rows,
) => List.unmodifiable(
  rows.map(
    (day) => DailyMovementTotal(
      date: requireValue(day.date, 'daily total date'),
      totalAmount: requireValue(day.totalAmount, 'daily total amount'),
      currency: requireValue(day.currency, 'daily total currency'),
    ),
  ),
);
