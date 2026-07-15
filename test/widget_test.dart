import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/model/bank_sync_preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/controllers/bank_sync_preferences_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/repository/bank_sync_preferences_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';
import 'fixtures/budget_snapshot.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/gmail_movement_importer.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/app/app.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/pages/profile_page.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expense_actions.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/auth_user.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository.dart';

void main() {
  testWidgets('a restored session opens Calendar after startup', (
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
      await tester.tap(find.byTooltip('Presupuesto'));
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
      await tester.tap(find.byTooltip('Presupuesto'));
      await tester.pumpAndSettle();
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
      await container
          .read(expenseActionsProvider)
          .save(
            ExpenseWriteRequest(
              date: DateTime.utc(2026, 12, 7),
              currency: CurrencyCode.pen,
              amount: 2500,
              source: 'CASH',
              comments: 'Gasto actualizado',
              categoryId: '507f1f77bcf86cd799439000',
            ),
            expenseId: 'test-expense',
          );

      await tester.tap(find.byTooltip('Presupuesto'));
      await tester.pumpAndSettle();

      expect(find.text('S/ 75,00'), findsOneWidget);
      expect(find.text('S/ 89,00'), findsNothing);
    },
  );

  testWidgets('a new session opens Calendar after signing in', (tester) async {
    await _openAuthenticated(
      tester,
      _StartupExpenses(),
      _StartupCategories(),
      restoreSession: false,
    );
    await tester.tap(find.text('Continuar con Google'));
    await tester.pumpAndSettle();

    expect(find.text('Gastos'), findsOneWidget);
    expect(find.text('Continuar con Google'), findsNothing);
  });

  for (final hasBanks in [false, true]) {
    testWidgets('manual Calendar sync respects saved banks ($hasBanks)', (
      tester,
    ) async {
      final expenses = _StartupExpenses();
      await _openAuthenticated(
        tester,
        expenses,
        _StartupCategories(),
        bankPreferences: _SyncBankPreferences(hasBanks),
      );
      final before = expenses.synced;
      await tester.tap(find.byTooltip('Sincronizar con Gmail'));
      await tester.pumpAndSettle();

      expect(expenses.synced, before + (hasBanks ? 1 : 0));
      expect(
        find.text(
          hasBanks
              ? 'No se encontraron movimientos nuevos.'
              : 'Selecciona y guarda tus bancos en Configuración.',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets(
    'Calendar reloads persisted movements after a partial Gmail failure',
    (tester) async {
      final expenses = _StartupExpenses();
      await _openAuthenticated(
        tester,
        expenses,
        _StartupCategories(),
        bankPreferences: const _SyncBankPreferences(true),
      );
      expect(find.text('Gasto importado antes del error'), findsNothing);
      expenses.failNextSync = true;
      await tester.tap(find.byTooltip('Sincronizar con Gmail'));
      await tester.pumpAndSettle();

      expect(find.text('Gasto importado antes del error'), findsOneWidget);
      expect(find.text('Error de un banco'), findsOneWidget);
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
  _StartupCategories categories, {
  bool restoreSession = true,
  BankSyncPreferencesRepository? bankPreferences,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          _FakeAuthRepository(restore: restoreSession),
        ),
        categoryRepositoryProvider.overrideWithValue(categories),
        if (bankPreferences != null)
          bankSyncPreferencesRepositoryProvider.overrideWithValue(
            bankPreferences,
          ),
        expenseWriterProvider.overrideWithValue(expenses),
        movementReaderProvider.overrideWithValue(expenses),
        gmailMovementImporterProvider.overrideWithValue(expenses),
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

class _SyncBankPreferences implements BankSyncPreferencesRepository {
  const _SyncBankPreferences(this.selected);

  final bool selected;

  @override
  Future<BankSyncPreferences> load() async => BankSyncPreferences(
    banks: const [(code: 'BCP', name: 'BCP')],
    selectedCodes: selected ? const {'BCP'} : const {},
  );

  @override
  Future<BankSyncPreferences> save(Set<String> selection) =>
      throw UnsupportedError('save');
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
  Future<CategoryBudgetSnapshot> loadBudget() async {
    findCalls++;
    return budgetFixture(_list());
  }

  List<ExpenseCategory> _list() =>
      saved ??
      const [
        ExpenseCategory(
          currency: CurrencyCode.pen,
          name: 'HOGAR',
          id: '507f1f77bcf86cd799439000',
          limit: CategoryLimit(amount: 10000, isExceeded: false, balance: 8900),
          recipientPatterns: [],
        ),
      ];

  @override
  Future<ExpenseCategory> create(CategoryDraft draft) async {
    final created = categoryFixture('507f1f77bcf86cd799439011', draft);
    saved = [..._list(), created];
    return created;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StartupExpenses
    implements ExpenseWriter, MovementReader, GmailMovementImporter {
  int synced = 0;
  bool failNextSync = false;
  bool _partialSaved = false;
  ExpenseWriteRequest? created;

  @override
  Future<String> create(ExpenseWriteRequest request) async {
    created = request;
    return 'new-expense';
  }

  @override
  Future<MovementPage<Movement>> searchMovements({
    required DateTime from,
    required DateTime to,
    required bool includeUndated,
    String? encodedCursor,
  }) async {
    return MovementPage(
      items: [
        Expense(
          id: 'test-expense',
          date: DateTime.utc(2026, 12, 7, 15),
          money: const Money(amount: 1100, currency: CurrencyCode.pen),
          source: created?.source ?? 'YAPE_PAYMENT',
          sourceShortDescription: created?.source ?? 'YAPE',
          comments: 'Gasto de prueba',
          category: 'Hogar',
        ),
        if (_partialSaved)
          Expense(
            id: 'partial-expense',
            date: DateTime.utc(2026, 12, 7, 14),
            money: const Money(amount: 100, currency: CurrencyCode.pen),
            source: 'CASH',
            comments: 'Gasto importado antes del error',
          ),
      ],
    );
  }

  @override
  Future<MovementSummary> summarize({
    required DateTime from,
    required DateTime to,
    required String targetCurrency,
  }) async => MovementSummary(
    expenses: MovementDirectionSummary(
      totalAmount: '11.00',
      days: [
        DailyMovementTotal(
          date: DateTime.utc(2026, 12, 7),
          totalAmount: '11.00',
          currency: 'PEN',
        ),
      ],
    ),
    incomes: MovementDirectionSummary(totalAmount: '0.00', days: const []),
    netDays: const [],
  );

  @override
  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  }) async {}

  @override
  Future<List<String>> sync(String gmailAccessToken) async {
    synced++;
    if (failNextSync) {
      _partialSaved = true;
      failNextSync = false;
      throw const NetworkFailure('Error de un banco');
    }
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
