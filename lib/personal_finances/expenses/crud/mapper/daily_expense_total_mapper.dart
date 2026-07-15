import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/daily_expense_total.dart';

List<DailyExpenseTotal> mapDailyExpenseTotals(
  List<DailyExpenseTotalDto> rows,
) => List.unmodifiable(
  rows.map(
    (day) => DailyExpenseTotal(
      date: requireValue(day.date, 'daily total date'),
      totalAmount: requireValue(day.totalAmount, 'daily total amount'),
      currency: requireValue(day.currency, 'daily total currency'),
    ),
  ),
);
