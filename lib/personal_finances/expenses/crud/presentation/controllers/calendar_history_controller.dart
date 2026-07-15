import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/daily_expense_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'period_expenses_controller.dart';

final calendarClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final calendarMonthExpensesProvider = FutureProvider.autoDispose
    .family<List<Expense>, DateTime>((ref, month) async {
      ref.watch(expenseDataRevisionProvider);
      final now = ref.watch(calendarClockProvider)();
      final (from, to) = _monthBounds(month, now);
      final today = limaWallTime(now);
      var active = true;
      ref.onDispose(() => active = false);
      return loadPeriodExpenses(
        ref.watch(expenseRepositoryProvider),
        ExpenseSearchCriteria(
          from: from,
          to: to,
          includeUndated:
              month.year == today.year && month.month == today.month,
        ),
        isActive: () => active,
      );
    });

final calendarMonthTotalsProvider = FutureProvider.autoDispose
    .family<CalendarMonthTotals, ({DateTime month, String currency})>((
      ref,
      period,
    ) async {
      ref.watch(expenseDataRevisionProvider);
      final (from, to) = _monthBounds(
        period.month,
        ref.watch(calendarClockProvider)(),
      );
      final totals = await ref
          .watch(expenseRepositoryProvider)
          .dailyTotals(from: from, to: to, targetCurrency: period.currency);
      return CalendarMonthTotals(totals);
    });

(DateTime, DateTime) _monthBounds(DateTime month, DateTime now) {
  final from = limaInstantFromWallTime(month);
  final monthEnd = limaInstantFromWallTime(
    DateTime(month.year, month.month + 1),
  ).subtract(const Duration(seconds: 1));
  final instant = now.toUtc();
  return (from, monthEnd.isAfter(instant) ? instant : monthEnd);
}

class CalendarMonthTotals {
  CalendarMonthTotals(List<DailyExpenseTotal> totals)
    : byDay = Map.unmodifiable({
        for (final total in totals)
          DateTime(total.date.year, total.date.month, total.date.day): total,
      });

  final Map<DateTime, DailyExpenseTotal> byDay;

  String amount({required int minimumScale}) {
    final amounts = byDay.values.map((day) => day.totalAmount.split('.'));
    final scale = amounts.fold(minimumScale, (scale, parts) {
      final fraction = parts.last;
      return parts.length == 2 && fraction.length > scale
          ? fraction.length
          : scale;
    });
    final sum = amounts.fold(BigInt.zero, (sum, parts) {
      final fraction = parts.length == 2 ? parts.last : '';
      return sum + BigInt.parse(parts.first + fraction.padRight(scale, '0'));
    });
    final digits = sum.toString().padLeft(scale + 1, '0');
    if (scale == 0) return digits;
    final decimal = digits.length - scale;
    return '${digits.substring(0, decimal)}.${digits.substring(decimal)}';
  }
}
