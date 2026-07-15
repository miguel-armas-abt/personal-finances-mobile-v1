import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/daily_expense_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/calendar_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/expenses_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_PE');
  });

  testWidgets(
    'given daily expenses when shown then their total is an outflow',
    (tester) async {
      final now = DateTime.now();
      final repository = _FakeExpenseRepository(today: now);
      final theme = AppTheme.dark();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expenseRepositoryProvider.overrideWithValue(repository),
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

      final weekday = DateFormat('EEEE', 'es').format(limaWallTime(now));
      final dayHeader = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.textSpan?.toPlainText().endsWith(' $weekday') ?? false),
        ),
      );
      final total = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.data == '- S/1.234,5678' &&
              widget.style == dayHeader.style,
        ),
      );
      expect(total.style?.color, theme.colorScheme.onSurfaceVariant);
      expect(total.style?.fontWeight, FontWeight.w400);
      expect(find.text('- S/280,00'), findsOneWidget);
    },
  );

  testWidgets('sync confirmation shows the configured initial period', (
    tester,
  ) async {
    await _openApp(tester, _FakeExpenseRepository());

    await tester.tap(find.text('Sincronizar Gmail'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'La primera sincronización busca correos de los últimos 360 días.',
      ),
      findsOneWidget,
    );
    expect(find.text('Continuar a Google'), findsOneWidget);
  });

  testWidgets(
    'given an expense when tapped then its prefilled edit form opens directly',
    (tester) async {
      await _openApp(tester, _FakeExpenseRepository());

      expect(find.text('PLIN'), findsOneWidget);

      await tester.tap(find.text('PLIN'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle del gasto'), findsNothing);

      expect(find.text('Editar gasto'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '280.00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'given a delete request when cancelled or confirmed then only confirmation submits',
    (tester) async {
      final repository = _FakeExpenseRepository();
      await _openApp(tester, repository);
      await tester.tap(find.text('PLIN'));
      await tester.pumpAndSettle();

      final delete = find.byTooltip('Eliminar gasto');
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(repository.deletedIds, isEmpty);
      expect(find.text('Editar gasto'), findsOneWidget);

      await tester.tap(delete);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      await tester.tap(
        find.descendant(
          of: dialog,
          matching: find.widgetWithText(FilledButton, 'Eliminar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.deletedIds, ['expense-id']);
      expect(find.text('Aún no tienes gastos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _openApp(
  WidgetTester tester,
  _FakeExpenseRepository repository,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(repository),
        categoryRepositoryProvider.overrideWithValue(_Categories()),
        expenseLookbackSettingsProvider.overrideWith(
          (_) async =>
              (assignmentLookbackDays: 120, initialCheckpointLookbackDays: 360),
        ),
        currenciesProvider.overrideWith((ref) => [CurrencyCode.pen]),
      ],
      child: MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.dark(),
        home: const ExpensesPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Categories implements CategoryRepository {
  @override
  Future<List<ExpenseCategory>> findAll() async => const [];

  @override
  Future<ExpenseCategory> create(ExpenseCategory category) =>
      throw UnimplementedError();

  @override
  Future<ExpenseCategory> update(
    String categoryId,
    ExpenseCategory category, {
    required bool updateExistingExpenses,
  }) => throw UnimplementedError();

  @override
  Future<void> delete(String categoryId) => throw UnimplementedError();

  @override
  Future<int> assignExisting({required bool overwriteExistingCategories}) =>
      throw UnimplementedError();
}

class _FakeExpenseRepository implements ExpenseRepository {
  _FakeExpenseRepository({this.today});

  final DateTime? today;
  final deletedIds = <String>[];

  @override
  Future<List<DailyExpenseTotal>> dailyTotals({
    required DateTime from,
    required DateTime to,
    String? targetCurrency,
  }) async {
    final date = today;
    if (date == null) return const [];
    return [
      DailyExpenseTotal(
        date: limaWallTime(date),
        totalAmount: '1234.5678',
        currency: 'PEN',
      ),
    ];
  }

  @override
  Future<String> create(ExpenseWriteRequest request) async {
    return 'expense-id';
  }

  @override
  Future<void> delete(String expenseId) async {
    deletedIds.add(expenseId);
  }

  @override
  Future<ExpensePageResult> search({
    required ExpenseSearchCriteria criteria,
    String? encodedCursor,
  }) async {
    return ExpensePageResult(
      expenses: deletedIds.isEmpty ? [_expense(date: today)] : [],
    );
  }

  @override
  Future<List<String>> sync(String gmailAccessToken) async {
    return const [];
  }

  @override
  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  }) async {}
}

Expense _expense({DateTime? date}) {
  return Expense(
    id: 'expense-id',
    date: date ?? DateTime(2026, 6, 30, 13, 44),
    money: const Money(amount: 28000, currency: CurrencyCode.pen),
    source: 'BCP_DEBIT_CARD',
    gmailMessageId: 'gmail-id',
    recipient: 'PLIN',
    category: 'Transferencias',
  );
}
