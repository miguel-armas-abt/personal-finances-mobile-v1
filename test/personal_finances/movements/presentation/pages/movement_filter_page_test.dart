import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/app/router/app_routes.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/category_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_filter_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_filter_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';

void main() {
  testWidgets(
    'given a category, opening expenses sets the current month and supports changing or clearing it',
    (tester) async {
      final reader = _Reader();
      final router = GoRouter(
        initialLocation: AppRoutes.home,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) => const CategoryFormPage(
              currency: CurrencyCode.pen,
              category: ExpenseCategory(
                id: 'food',
                name: 'COMIDA',
                currency: CurrencyCode.pen,
                limit: CategoryLimit(
                  amount: 1000,
                  balance: 900,
                  isExceeded: false,
                ),
                recipientPatterns: [],
              ),
            ),
            routes: [
              GoRoute(
                path: AppRoutes.movementFiltersSegment,
                builder: (_, state) => MovementFilterPage(
                  preset: state.extra as MovementFilterPreset?,
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            movementFilterReaderProvider.overrideWithValue(reader),
            categoryRepositoryProvider.overrideWithValue(_Categories()),
            currenciesProvider.overrideWith((_) => [CurrencyCode.pen]),
            expenseTimeZoneProvider.overrideWithValue(
              ExpenseTimeZone('America/Lima'),
            ),
            calendarClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 3, 2, 4),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('View expenses'));
      await tester.pumpAndSettle();

      expect(reader.requests.single.$1, (
        scope: MovementSearchScope.expense,
        from: DateTime.utc(2026, 3, 1, 5),
        to: DateTime.utc(2026, 4, 1, 4, 59, 59, 999),
        text: null,
        categoryId: 'food',
        currency: null,
      ));
      expect(find.text('COMIDA'), findsOneWidget);
      expect(find.byTooltip('Clear dates'), findsOneWidget);

      await tester.tap(
        find.widgetWithIcon(OutlinedButton, Icons.date_range_outlined),
      );
      await tester.pumpAndSettle();
      final picker = find.byType(DateRangePickerDialog);
      final strings = MaterialLocalizations.of(tester.element(picker));
      await tester.tap(find.byTooltip(strings.inputDateModeButtonLabel));
      await tester.pumpAndSettle();
      final dates = find.descendant(
        of: picker,
        matching: find.byType(TextField),
      );
      await tester.enterText(
        dates.first,
        strings.formatCompactDate(DateTime(2026, 2, 1)),
      );
      await tester.enterText(
        dates.last,
        strings.formatCompactDate(DateTime(2026, 2, 28)),
      );
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();
      expect(reader.requests.last.$1.from, DateTime.utc(2026, 2, 1, 5));
      expect(
        reader.requests.last.$1.to,
        DateTime.utc(2026, 3, 1, 4, 59, 59, 999),
      );
      expect(reader.requests.last.$1.categoryId, 'food');

      await tester.tap(find.byTooltip('Clear dates'));
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();
      expect(reader.requests.last.$1.from, isNull);
      expect(reader.requests.last.$1.to, isNull);
      expect(reader.requests.last.$1.categoryId, 'food');

      await tester.tap(find.widgetWithText(ChoiceChip, 'Income'));
      await tester.enterText(find.byType(TextField), ' salario ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(reader.requests.last.$1.scope, MovementSearchScope.income);
      expect(reader.requests.last.$1.categoryId, isNull);
      expect(reader.requests.last.$1.text, 'salario');
    },
  );

  test('pagination stops when the server repeats a cursor', () async {
    final reader = _Reader(nextCursor: 'page-two');
    final container = ProviderContainer.test(
      overrides: [movementFilterReaderProvider.overrideWithValue(reader)],
    );
    final provider = movementFilterProvider((
      scope: MovementSearchScope.all,
      from: null,
      to: null,
      text: null,
      categoryId: null,
      currency: null,
    ));
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    await container.read(provider.future);
    final controller = container.read(provider.notifier);
    await controller.loadMore();
    await controller.loadMore();

    expect(reader.requests.map((request) => request.$2), [null, 'page-two']);
    expect(container.read(provider).requireValue.nextCursor, isNull);
  });
}

class _Reader implements MovementFilterReader {
  _Reader({this.nextCursor});

  final String? nextCursor;
  final requests = <(MovementFilter, String?)>[];

  @override
  Future<MovementPage<Movement>> filterMovements(
    MovementFilter filter, {
    String? encodedCursor,
  }) async {
    requests.add((filter, encodedCursor));
    return MovementPage(items: const [], nextCursor: nextCursor);
  }
}

class _Categories implements CategoryRepository {
  @override
  Future<CategoryBudgetSnapshot> loadBudget() async =>
      const CategoryBudgetSnapshot(categories: [], totals: []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
