import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

class CalendarMovementIcon extends StatelessWidget {
  const CalendarMovementIcon({this.income = false, super.key});

  final bool income;

  @override
  Widget build(BuildContext context) {
    final color = income
        ? AppTheme.calendarIncomeSummaryAccent
        : AppTheme.calendarExpenseSummaryAccent;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.fromBorderSide(BorderSide(color: color, width: 1.4)),
      ),
      child: SizedBox.square(
        dimension: 22,
        child: Icon(
          income ? Icons.trending_up : Icons.trending_down,
          size: 14,
          color: color,
        ),
      ),
    );
  }
}
