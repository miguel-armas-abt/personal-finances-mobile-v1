import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/calendar_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_PE');
  });

  testWidgets(
    'given income and expense totals then the daily net is gray and regular',
    (tester) async {
      final now = DateTime.now();
      final repository = _CalendarMovements(now);
      final theme = AppTheme.dark();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            movementReaderProvider.overrideWithValue(repository),
            currenciesProvider.overrideWith((ref) => [CurrencyCode.pen]),
          ],
          child: MaterialApp(
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: theme,
            home: const CalendarPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final weekday = DateFormat(
        'EEEE',
        'es',
      ).format(ExpenseTimeZone('America/Lima').wallTime(now));
      final dayHeader = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.textSpan?.toPlainText().endsWith(' $weekday') ?? false),
        ),
      );
      final total = tester.widget<Text>(find.text('+ S/765,4322'));
      expect(total.style?.color, theme.colorScheme.onSurfaceVariant);
      expect(dayHeader.style?.fontWeight, FontWeight.w400);
      expect(total.style?.fontWeight, FontWeight.w400);
      final movement = tester.widget<Text>(find.text('S/280,00'));
      expect(movement.style?.fontWeight, FontWeight.w700);
      expect(find.text('- S/8.888,12'), findsOneWidget);
    },
  );
}

class _CalendarMovements implements MovementReader {
  const _CalendarMovements(this.today);

  final DateTime today;

  @override
  Future<MovementSummary> summarize({
    required DateTime from,
    required DateTime to,
    required String targetCurrency,
  }) async => MovementSummary(
    expenses: MovementDirectionSummary(
      totalAmount: '8888.12',
      days: [
        DailyMovementTotal(
          date: ExpenseTimeZone('America/Lima').wallTime(today),
          totalAmount: '1234.5678',
          currency: 'PEN',
        ),
      ],
    ),
    incomes: MovementDirectionSummary(
      totalAmount: '2000.00',
      days: [
        DailyMovementTotal(
          date: ExpenseTimeZone('America/Lima').wallTime(today),
          totalAmount: '2000.00',
          currency: 'PEN',
        ),
      ],
    ),
    netDays: [
      DailyMovementTotal(
        date: ExpenseTimeZone('America/Lima').wallTime(today),
        totalAmount: '765.4322',
        currency: 'PEN',
      ),
    ],
  );

  @override
  Future<MovementPage<Movement>> searchMovements({
    required DateTime from,
    required DateTime to,
    required bool includeUndated,
    String? encodedCursor,
  }) async => MovementPage(items: [_expense(today)]);
}

Expense _expense(DateTime date) {
  return Expense(
    id: 'expense-id',
    date: date,
    money: const Money(amount: 28000, currency: CurrencyCode.pen),
    source: 'BCP_EXPENSES_DEBIT_CARD',
    gmailMessageId: 'gmail-id',
    recipient: 'PLIN',
    category: 'Transferencias',
  );
}
