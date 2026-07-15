import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/app/app.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/auth_user.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/daily_expense_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/calendar_page.dart';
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

      final total = tester.widget<Text>(find.text('- S/1.234,5678').last);
      final weekday = DateFormat('EEEE', 'es').format(limaWallTime(now));
      final dayHeader = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.textSpan?.toPlainText().endsWith(' $weekday') ?? false),
        ),
      );
      expect(total.style, dayHeader.style);
      expect(total.style?.color, theme.colorScheme.onSurfaceVariant);
      expect(total.style?.fontWeight, FontWeight.w400);
      expect(find.text('- S/280,00'), findsOneWidget);
    },
  );

  testWidgets('given an expense when edit is selected then edit form opens', (
    tester,
  ) async {
    await _openApp(tester, _FakeExpenseRepository());

    expect(find.text('PLIN'), findsOneWidget);

    await tester.tap(find.text('PLIN'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle del gasto'), findsOneWidget);

    await tester.tap(find.text('Editar gasto'));
    await tester.pumpAndSettle();

    expect(find.text('Editar gasto'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '280.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'given a delete request when cancelled or confirmed then only confirmation submits',
    (tester) async {
      final repository = _FakeExpenseRepository();
      await _openApp(tester, repository);
      await tester.tap(find.text('PLIN'));
      await tester.pumpAndSettle();

      final delete = find.widgetWithText(FilledButton, 'Eliminar gasto');
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(repository.deletedIds, isEmpty);
      expect(find.text('Detalle del gasto'), findsOneWidget);

      await tester.tap(delete);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      await tester.tap(find.descendant(of: dialog, matching: delete));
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
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        expenseRepositoryProvider.overrideWithValue(repository),
      ],
      child: const PersonalFinancesApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<String> requestGmailAccessToken() async {
    return 'gmail-token';
  }

  @override
  Future<String?> requestGmailAccessTokenIfAuthorized() async => null;

  @override
  Future<UserSession?> restoreSession() async {
    return const UserSession(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      expiresIn: 1800,
      user: AuthUser(
        id: 'user-id',
        email: 'user@example.com',
        fullName: 'User Example',
        plan: 'FREE',
        gmailConnected: true,
      ),
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<UserSession> signInWithGoogle() async {
    final session = await restoreSession();
    return session!;
  }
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
    recipient: 'PLIN',
    category: 'Transferencias',
  );
}
