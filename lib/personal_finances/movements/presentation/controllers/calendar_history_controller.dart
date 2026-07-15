import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/load_movement_pages.dart';

final calendarClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final calendarMonthProvider = FutureProvider.autoDispose
    .family<CalendarMonthSnapshot, DateTime>((ref, month) async {
      ref.watch(movementRevisionProvider);
      final now = ref.watch(calendarClockProvider)();
      final zone = ref.watch(expenseTimeZoneProvider);
      final currency = ref.watch(
        preferencesProvider.select((preferences) => preferences.currency),
      );
      final (from, to) = _monthBounds(month, now, zone);
      final today = zone.wallTime(now);
      final reader = ref.watch(movementReaderProvider);
      var active = true;
      ref.onDispose(() => active = false);

      Future<MovementSummary?> summary() async {
        try {
          return await reader.summarize(
            from: from,
            to: to,
            targetCurrency: currency,
          );
        } on AppFailure {
          return null;
        }
      }

      try {
        final (movements, monthly) = await (
          loadMovementPages(
            (cursor) => reader.searchMovements(
              encodedCursor: cursor,
              from: from,
              to: to,
              includeUndated:
                  month.year == today.year && month.month == today.month,
            ),
            isActive: () => active,
          ),
          summary(),
        ).wait;
        return CalendarMonthSnapshot(
          movements: movements,
          expenseTotals: monthly?.expenses,
          incomeTotals: monthly?.incomes,
          netByDay: monthly?.netByDay ?? const {},
        );
      } on ParallelWaitError catch (failure) {
        final (movements, summary) =
            failure.errors as (AsyncError?, AsyncError?);
        final cause = movements ?? summary;
        if (cause == null) rethrow;
        Error.throwWithStackTrace(cause.error, cause.stackTrace);
      }
    });

class CalendarMonthSnapshot {
  const CalendarMonthSnapshot({
    required this.movements,
    required this.expenseTotals,
    required this.incomeTotals,
    required this.netByDay,
  });

  final List<Movement> movements;
  final MovementDirectionSummary? expenseTotals;
  final MovementDirectionSummary? incomeTotals;
  final Map<DateTime, DailyMovementTotal> netByDay;
}

(DateTime, DateTime) _monthBounds(
  DateTime month,
  DateTime now,
  ExpenseTimeZone zone,
) {
  final from = zone.instantFromWallTime(month);
  final monthEnd = zone
      .instantFromWallTime(DateTime(month.year, month.month + 1))
      .subtract(const Duration(milliseconds: 1));
  final instant = now.toUtc();
  return (from, monthEnd.isAfter(instant) ? instant : monthEnd);
}
