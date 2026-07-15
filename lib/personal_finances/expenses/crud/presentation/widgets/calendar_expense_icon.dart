import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

class CalendarExpenseIcon extends StatelessWidget {
  const CalendarExpenseIcon({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.fromBorderSide(
        BorderSide(color: AppTheme.calendarExpenseSummaryAccent, width: 1.4),
      ),
    ),
    child: SizedBox.square(
      dimension: 22,
      child: Icon(
        Icons.trending_down,
        size: 14,
        color: AppTheme.calendarExpenseSummaryAccent,
      ),
    ),
  );
}
