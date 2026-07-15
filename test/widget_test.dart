import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/app/app.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/pages/profile_page.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/daily_expense_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expenses_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/auth_user.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository.dart';

void main() {
  testWidgets('a restored session renders Budget and Calendar after startup', (
    tester,
  ) async {
    final expenses = _StartupExpenses();
    final categories = _StartupCategories();
    await _openAuthenticated(tester, expenses, categories);

    expect(find.byTooltip('Presupuesto'), findsOneWidget);
    expect(find.byTooltip('Más'), findsNothing);
    expect(find.byTooltip('Perfil'), findsOneWidget);
    expect(find.text('UE'), findsOneWidget);
    expect(find.byTooltip('Abrir menú de creación'), findsOneWidget);
    expect(categories.findCalls, 1);
    expect(expenses.synced, 1);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Calendario'));
    await tester.pumpAndSettle();
    expect(find.text('Gastos'), findsOneWidget);
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.byTooltip('Perfil'), findsNothing);
    expect(find.text('Perfil'), findsNothing);
    expect(find.text('user@example.com'), findsOneWidget);

    await tester.tap(find.text('Exportar/Importar datos'));
    await tester.pumpAndSettle();
    expect(find.text('Exportar datos'), findsOneWidget);
    expect(find.text('Exportar'), findsWidgets);
    expect(find.text('Importar'), findsOneWidget);
    await tester.tap(find.text('Importar'));
    await tester.pumpAndSettle();
    expect(find.text('Importar datos'), findsOneWidget);
    expect(find.text('Seleccionar archivo CSV'), findsOneWidget);
    expect(find.byTooltip('Perfil'), findsNothing);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('user@example.com'), findsOneWidget);

    await tester.tap(find.text('Configuración'));
    await tester.pumpAndSettle();
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Conectar Gmail'), findsOneWidget);
    expect(find.byTooltip('Perfil'), findsNothing);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('user@example.com'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Gasto de prueba'), findsOneWidget);
    await tester.tap(find.text('Gasto de prueba'));
    await tester.pumpAndSettle();
    expect(find.text('Editar gasto'), findsOneWidget);
    expect(find.text('YAPE'), findsOneWidget);
    expect(find.text('Origen · YAPE'), findsNothing);
    expect(tester.takeException(), isNull);

    expect(find.byTooltip('Perfil'), findsNothing);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(tester.widget<AlertDialog>(dialog).content, isNull);
    expect(find.widgetWithText(TextButton, 'Cancelar'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await tester.pumpAndSettle();
    expect(find.text('Continuar con Google'), findsOneWidget);
    expect(find.byTooltip('Perfil'), findsNothing);
  });

  testWidgets(
    'given a compact budget tab, when saving and switching tabs, then the category stays visible',
    (tester) async {
      await _openAuthenticated(
        tester,
        _StartupExpenses(),
        _StartupCategories(),
      );
      tester.view.physicalSize = const Size(320, 700);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Abrir menú de creación'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo gasto'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Categoría'));
      await tester.pumpAndSettle();
      final name = find.widgetWithText(TextFormField, 'Nombre');
      final budget = find.widgetWithText(TextFormField, 'Presupuesto mensual');
      const category = 'Compras escolares y actividades familiares';
      await tester.enterText(name, category);
      expect(find.byTooltip('Perfil'), findsNothing);
      expect(find.text(category.toUpperCase()), findsOneWidget);
      await tester.enterText(budget, '7923184585.25');
      await tester.tap(find.byTooltip('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text(category.toUpperCase()), findsOneWidget);
      await tester.tap(find.byTooltip('Calendario'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Abrir menú de creación'), findsOneWidget);
      expect(find.byTooltip('Nueva categoría'), findsNothing);

      await tester.tap(find.byTooltip('Presupuesto'));
      await tester.pumpAndSettle();
      expect(find.text(category.toUpperCase()), findsOneWidget);
      expect(find.text('Guardar cambios'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'given a categorized expense update then Budget reloads balances',
    (tester) async {
      final expenses = _StartupExpenses();
      final categories = _StartupCategories();
      await _openAuthenticated(tester, expenses, categories);
      expect(find.text('S/ 89,00'), findsOneWidget);
      await tester.tap(find.byTooltip('Calendario'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      categories.saved = const [
        ExpenseCategory(
          id: '507f1f77bcf86cd799439000',
          name: 'HOGAR',
          currency: CurrencyCode.pen,
          limit: CategoryLimit(amount: 10000, isExceeded: false, balance: 7500),
          recipientPatterns: [],
        ),
      ];
      final updated = await container
          .read(expensesControllerProvider.notifier)
          .update(
            expenseId: 'test-expense',
            request: ExpenseWriteRequest(
              date: DateTime.utc(2026, 12, 7),
              currency: CurrencyCode.pen,
              amount: 2500,
              source: 'CASH',
              comments: 'Gasto actualizado',
              categoryId: '507f1f77bcf86cd799439000',
            ),
          );
      expect(updated, isTrue);
      await tester.tap(find.byTooltip('Presupuesto'));
      await tester.pumpAndSettle();

      expect(find.text('S/ 75,00'), findsOneWidget);
      expect(find.text('S/ 89,00'), findsNothing);
    },
  );

  testWidgets('creating a cash expense uses the same form and sends CASH', (
    tester,
  ) async {
    final expenses = _StartupExpenses();
    await _openAuthenticated(tester, expenses, _StartupCategories());
    await tester.tap(find.byTooltip('Calendario'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir menú de creación'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Categoría'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Gastos'));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo gasto'), findsOneWidget);
    expect(find.text('Destinatario'), findsNothing);
    expect(find.text('Origen'), findsNothing);
    expect(find.text('Efectivo'), findsNothing);
    expect(find.byTooltip('Eliminar gasto'), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Moneda'), findsNothing);
    final amount = find.widgetWithText(TextFormField, 'Monto');
    final currency = find.byType(DesignOptionPicker<CurrencyCode>);
    expect(
      tester.getRect(currency).left,
      greaterThan(tester.getRect(amount).right),
    );
    expect(tester.getRect(currency).top, tester.getRect(amount).top);
    final date = find.widgetWithText(ListTile, 'Fecha');
    final time = find.widgetWithText(ListTile, 'Hora');
    expect(tester.getRect(date).top, tester.getRect(time).top);

    final category = find.byKey(const ValueKey('expense category picker'));
    expect(
      tester.getBottomLeft(find.text('Categoría')).dy,
      lessThan(tester.getTopLeft(category).dy),
    );
    expect(find.text('Sin definir'), findsWidgets);
    await tester.tap(category);
    await tester.pumpAndSettle();
    final categorySheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: categorySheet, matching: find.text('Sin definir')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: categorySheet, matching: find.text('HOGAR')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(amount, '12.34');
    await tester.tap(find.byTooltip('Guardar'));
    await tester.pumpAndSettle();

    expect(expenses.created?.source, 'CASH');
    expect(expenses.created?.categoryId, '507f1f77bcf86cd799439000');
    expect(expenses.created?.amount, 1234);
    expect(expenses.created?.comments, isEmpty);
    expect(find.text('Nuevo gasto'), findsNothing);
    await tester.tap(find.text('Gasto de prueba'));
    await tester.pumpAndSettle();
    expect(find.text('Efectivo'), findsOneWidget);
    expect(find.text('CASH'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'given unauthenticated user when app starts then login action is visible',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          ],
          child: const PersonalFinancesApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Personal Finances'), findsOneWidget);
      expect(find.text('Continuar con Google'), findsOneWidget);
    },
  );
}

Future<void> _openAuthenticated(
  WidgetTester tester,
  _StartupExpenses expenses,
  _StartupCategories categories,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          _FakeAuthRepository(restore: true),
        ),
        categoryRepositoryProvider.overrideWithValue(categories),
        expenseRepositoryProvider.overrideWithValue(expenses),
        currenciesProvider.overrideWith((ref) => [CurrencyCode.pen]),
        calendarClockProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 7, 16),
        ),
      ],
      child: const PersonalFinancesApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.restore = false});

  final bool restore;
  @override
  Future<String> requestGmailAccessToken() async {
    return 'gmail-token';
  }

  @override
  Future<String?> requestGmailAccessTokenIfAuthorized() async =>
      restore ? 'fake-gmail-token' : null;

  @override
  Future<UserSession?> restoreSession() async =>
      restore ? signInWithGoogle() : null;

  @override
  Future<void> signOut() async {}

  @override
  Future<UserSession> signInWithGoogle() async {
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
}

class _StartupCategories implements CategoryRepository {
  List<ExpenseCategory>? saved;
  int findCalls = 0;

  @override
  Future<List<ExpenseCategory>> findAll() async {
    findCalls++;
    return saved ??
        const [
          ExpenseCategory(
            currency: CurrencyCode.pen,
            name: 'HOGAR',
            id: '507f1f77bcf86cd799439000',
            limit: CategoryLimit(
              amount: 10000,
              isExceeded: false,
              balance: 8900,
            ),
            recipientPatterns: [],
          ),
        ];
  }

  @override
  Future<ExpenseCategory> create(ExpenseCategory category) async {
    final current = await findAll();
    final created = ExpenseCategory(
      id: '507f1f77bcf86cd799439011',
      name: category.name,
      currency: category.currency,
      limit: category.limit,
      recipientPatterns: category.recipientPatterns,
      matching: category.matching,
    );
    saved = [...current, created];
    return created;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StartupExpenses implements ExpenseRepository {
  int synced = 0;
  ExpenseWriteRequest? created;

  @override
  Future<String> create(ExpenseWriteRequest request) async {
    created = request;
    return 'new-expense';
  }

  @override
  Future<ExpensePageResult> search({
    required ExpenseSearchCriteria criteria,
    String? encodedCursor,
  }) async {
    return ExpensePageResult(
      expenses: [
        Expense(
          id: 'test-expense',
          date: DateTime.utc(2026, 12, 7, 15),
          money: const Money(amount: 1100, currency: CurrencyCode.pen),
          source: created?.source ?? 'YAPE_PAYMENT',
          sourceShortDescription: created?.source ?? 'YAPE',
          comments: 'Gasto de prueba',
          category: 'Hogar',
        ),
      ],
    );
  }

  @override
  Future<List<DailyExpenseTotal>> dailyTotals({
    required DateTime from,
    required DateTime to,
    String? targetCurrency,
  }) async => [
    DailyExpenseTotal(
      date: DateTime.utc(2026, 12, 7),
      totalAmount: '11.00',
      currency: 'PEN',
    ),
  ];

  @override
  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  }) async {}

  @override
  Future<List<String>> sync(String gmailAccessToken) async {
    synced++;
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
