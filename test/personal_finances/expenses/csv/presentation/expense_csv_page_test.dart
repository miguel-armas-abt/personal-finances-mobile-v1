import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/auth_user.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_state.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/model/expense_csv_file.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/presentation/controllers/expense_csv_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/presentation/pages/expense_csv_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/repository/expense_csv_files.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/repository/expense_csv_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  testWidgets(
    'given a compact screen when saving then the chosen export filters reach the repository',
    (tester) async {
      final (repository, files, _) = await _open(tester);
      expect(find.text('Exportar datos'), findsOneWidget);
      expect(find.text('Gastos'), findsOneWidget);

      await tester.tap(find.text('Mes actual'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todo el historial').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Panadería  ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final category = find.text('Todas las categorías');
      await tester.ensureVisible(category);
      await tester.tap(category);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('HOGAR')),
      );
      await tester.pumpAndSettle();

      final currency = find.text('Todas las monedas');
      await tester.ensureVisible(currency);
      await tester.tap(currency);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: sheet, matching: find.text('PEN')));
      await tester.pumpAndSettle();

      final save = find.byTooltip('Guardar CSV');
      await tester.ensureVisible(save);
      expect(
        find.descendant(of: save, matching: find.byIcon(Icons.arrow_downward)),
        findsOneWidget,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(repository.criteria?.recipient, 'Panadería');
      expect(repository.criteria?.categoryId, 'household');
      expect(repository.criteria?.currency, 'PEN');
      expect(repository.criteria?.from, isNull);
      expect(repository.criteria?.to, isNull);
      expect(files.saved?.name, 'selected.csv');
      expect(find.text('CSV guardado.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'given an import file when submitted then expenses are refreshed once',
    (tester) async {
      final (repository, _, container) = await _open(tester);

      await tester.tap(find.text('Importar'));
      await tester.pumpAndSettle();
      expect(find.text('Importar datos'), findsOneWidget);
      final import = find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Importar CSV',
      );
      expect(tester.widget<IconButton>(import).onPressed, isNull);
      expect(
        find.descendant(of: import, matching: find.byIcon(Icons.arrow_upward)),
        findsOneWidget,
      );
      await tester.tap(find.text('Seleccionar archivo CSV'));
      await tester.pumpAndSettle();
      expect(find.text('selected.csv'), findsOneWidget);

      await tester.tap(import);
      await tester.pumpAndSettle();

      expect(repository.imported?.name, 'selected.csv');
      expect(container.read(movementRevisionProvider), 1);
      expect(find.text('Gastos importados.'), findsOneWidget);
      expect(find.text('selected.csv'), findsNothing);
    },
  );
}

Future<(_Repository, _Files, ProviderContainer)> _open(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(320, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final repository = _Repository();
  final files = _Files();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        expenseCsvRepositoryProvider.overrideWithValue(repository),
        expenseCsvFilesProvider.overrideWithValue(files),
        authControllerProvider.overrideWith(_SignedIn.new),
        categoriesControllerProvider.overrideWith(_Categories.new),
        currenciesProvider.overrideWith(
          (ref) async => const [CurrencyCode.pen],
        ),
      ],
      child: MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.4)),
          child: child!,
        ),
        home: const ExpenseCsvPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ExpenseCsvPage)),
  );
  return (repository, files, container);
}

ExpenseCsvFile _file() =>
    ExpenseCsvFile(name: 'selected.csv', bytes: Uint8List.fromList([1, 2, 3]));

class _Repository implements ExpenseCsvRepository {
  ExpenseSearchCriteria? criteria;
  ExpenseCsvFile? imported;

  @override
  Future<ExpenseCsvFile> export(ExpenseSearchCriteria criteria) async {
    this.criteria = criteria;
    return _file();
  }

  @override
  Future<void> import(ExpenseCsvFile file) async {
    imported = file;
  }
}

class _Files implements ExpenseCsvFiles {
  ExpenseCsvFile? saved;

  @override
  Future<ExpenseCsvFile> choose() async => _file();

  @override
  Future<bool> save(ExpenseCsvFile file) async {
    saved = file;
    return true;
  }
}

class _Categories extends CategoriesController {
  @override
  Future<CategoryBudgetSnapshot> build() async => const CategoryBudgetSnapshot(
    categories: [
      ExpenseCategory(
        id: 'household',
        name: 'HOGAR',
        currency: CurrencyCode.pen,
        limit: CategoryLimit(amount: 0, isExceeded: false, balance: 0),
        recipientPatterns: [],
      ),
    ],
    totals: [],
  );
}

class _SignedIn extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
    UserSession(
      accessToken: 'test',
      refreshToken: 'test',
      expiresIn: 3600,
      user: AuthUser(
        id: 'test',
        email: 'test@example.invalid',
        fullName: 'Test User',
        plan: 'FREE',
        gmailConnected: false,
      ),
    ),
  );
}
