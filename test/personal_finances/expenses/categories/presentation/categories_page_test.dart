import '../../../../fixtures/budget_snapshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_icons.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/categories_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  testWidgets(
    'switching cadence shows independent currency totals without dates at 200% text',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final march = CategoryBudgetWindow(
        DateTime.utc(2027, 3),
        DateTime.utc(2027, 4),
      );
      final year = CategoryBudgetWindow(DateTime.utc(2027), DateTime.utc(2028));
      await _pumpCategories(
        tester,
        AppTheme.light(),
        [
          _category('Mercado', limit: 50000, spent: 32000, window: march),
          _category(
            'Viajes',
            limit: 120000,
            spent: 70000,
            period: CategoryBudgetPeriod.annual,
            window: year,
          ),
          _category(
            'Seguro',
            limit: 60000,
            spent: 0,
            period: CategoryBudgetPeriod.annual,
            window: year,
            currency: const CurrencyCode('USD', r'$'),
          ),
        ],
        textScale: 2,
        disableAnimations: true,
      );

      final summary = find.byKey(const ValueKey('budget-summary'));
      Finder display(String text) =>
          find.descendant(of: summary, matching: find.text(text));
      expect(display('marzo de 2027'), findsNothing);
      expect(display('S/ 500,00'), findsOneWidget);
      expect(tester.widget<Text>(display('S/ 500,00')).style?.fontSize, 28);
      expect(display('S/ 1.200,00'), findsNothing);
      await tester.tap(find.text('Anual'));
      await tester.pumpAndSettle();

      expect(display('Enero a diciembre de 2027'), findsNothing);
      expect(display('PEN'), findsOneWidget);
      expect(display('USD'), findsOneWidget);
      expect(display('S/ 1.200,00'), findsOneWidget);
      expect(display(r'$ 600,00'), findsOneWidget);
      expect(display('S/ 500,00'), findsNothing);
      expect(find.text('MERCADO'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('refreshes from the server when Lima enters the next period', (
    tester,
  ) async {
    var now = DateTime.utc(2027, 1, 1, 4, 59, 59);
    final repository = _RolloverRepository(() => now);
    final container = ProviderContainer(
      overrides: [
        categoryRepositoryProvider.overrideWithValue(repository),
        categoryBudgetClockProvider.overrideWithValue(() => now),
      ],
    );
    try {
      container.listen(categoriesControllerProvider, (_, _) {});
      final before = (await container.read(
        categoriesControllerProvider.future,
      )).categories.single;
      expect(before.budgetWindow?.start, DateTime.utc(2026, 12));
      expect(repository.loads, 1);

      now = DateTime.utc(2027, 1, 1, 5);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      final after = (await container.read(
        categoriesControllerProvider.future,
      )).categories.single;
      expect(repository.loads, 2);
      expect(after.budgetWindow?.start, DateTime.utc(2027));
    } finally {
      container.dispose();
    }
  });

  for (final theme in [AppTheme.dark(), AppTheme.light()]) {
    testWidgets(
      'given no categories, the budget shows one centered message in ${theme.brightness.name}',
      (tester) async {
        const screen = Size(390, 844);
        await tester.binding.setSurfaceSize(screen);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await _pumpCategories(tester, theme, []);

        final message = find.text('Aún no tienes categorías');
        final icon = find.byIcon(Icons.account_balance_wallet_outlined);
        final create = find.byTooltip('Abrir menú de creación');
        expect(message, findsOneWidget);
        expect(icon, findsOneWidget);
        expect(create.hitTestable(), findsOneWidget);
        expect(find.byType(Card), findsNothing);
        expect(
          find.text('Añade una categoría para organizar tus gastos.'),
          findsNothing,
        );
        expect(tester.getCenter(message).dx, screen.width / 2);
        expect(tester.getCenter(icon).dx, screen.width / 2);
        expect(tester.getCenter(message).dy, greaterThan(screen.height / 3));
        expect(tester.getCenter(message).dy, lessThan(screen.height * 2 / 3));
        expect(
          tester.getBottomLeft(icon).dy,
          lessThan(tester.getTopLeft(message).dy),
        );
        expect(
          tester.getBottomLeft(message).dy,
          lessThan(tester.getTopLeft(create).dy),
        );
        final messageStyle = tester.widget<Text>(message).style!;
        expect(messageStyle.fontWeight, FontWeight.w400);
        expect(messageStyle.color, theme.colorScheme.onSurfaceVariant);
        expect(
          _contrast(messageStyle.color!, theme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(4.5),
        );

        await tester.tap(create);
        await tester.pumpAndSettle();
        expect(find.text('Categoría'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given a compact viewport and reduced motion, the empty budget supports large text',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(280, 300));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pumpCategories(
        tester,
        AppTheme.dark(),
        [],
        textScale: 2.4,
        disableAnimations: true,
      );

      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
      await tester.ensureVisible(find.text('Aún no tienes categorías'));
      await tester.pumpAndSettle();
      expect(
        find.text('Aún no tienes categorías').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows the limit by the title and omits spent amounts', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpCategories(tester, AppTheme.dark(), [
      _category('Pareja', limit: 20000, spent: 1950, icon: 'food'),
      _category('Entretenimiento', limit: 10000, spent: 22248),
      _category('Oficina', limit: 10000, spent: 0, icon: 'another_client_icon'),
      _category('Hogar', limit: 10000, spent: 10000),
    ]);

    final name = find.text('PAREJA');
    final limit = _cardText('PAREJA', 'S/ 200,00');
    final balance = _cardText('PAREJA', 'S/ 180,50');
    expect(tester.getCenter(name).dx, lessThan(tester.getCenter(limit).dx));
    expect(tester.getCenter(name).dy, closeTo(tester.getCenter(limit).dy, 1));
    expect(
      tester.getCenter(balance).dy,
      greaterThan(tester.getCenter(limit).dy),
    );
    expect(tester.widget<Text>(balance).style?.fontSize, 13);
    expect(find.text('Gastado'), findsNothing);
    expect(find.text('Límite'), findsNothing);
    expect(_cardText('PAREJA', 'S/ 19,50'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Límite S/ 200,00')), findsWidgets);
    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    expect(_cardText('OFICINA', 'OF'), findsOneWidget);
    expect(_cardText('ENTRETENIMIENTO', 'Excedido'), findsOneWidget);
    expect(_cardText('ENTRETENIMIENTO', 'S/ 122,48'), findsOneWidget);
    expect(_cardText('ENTRETENIMIENTO', 'S/ 222,48'), findsNothing);
    expect(_cardText('OFICINA', 'Disponible'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'totals use category limits grouped by currency and refresh with the list',
    (tester) async {
      const usd = CurrencyCode('USD', r'$');
      const cad = CurrencyCode('CAD', r'$');
      final categories = [
        _category('Alimentación', limit: 10099, spent: 1900),
        _category('Hogar', limit: 23002, spent: 23003),
        _category('Salud', limit: 4100, spent: 0, currency: usd),
        _category('Educación', limit: 1200, spent: 0, currency: cad),
      ];
      await _pumpCategories(tester, AppTheme.dark(), categories);

      final title = find.text('Presupuesto total');
      final summary = find.byKey(const ValueKey('budget-summary'));
      expect(title, findsNothing);
      expect(
        find.descendant(of: summary, matching: find.byType(InkWell)),
        findsNothing,
      );
      expect(
        tester.getBottomLeft(summary).dy,
        lessThan(tester.getTopLeft(_card('ALIMENTACIÓN')).dy),
      );
      for (final item in [
        'PEN',
        'S/ 331,01',
        'CAD',
        r'$ 12,00',
        'USD',
        r'$ 41,00',
      ]) {
        expect(
          find.descendant(of: summary, matching: find.text(item)),
          findsOneWidget,
        );
      }

      final container = ProviderScope.containerOf(tester.element(summary));
      final controller =
          container.read(categoriesControllerProvider.notifier)
              as _TestCategoriesController;
      controller.replace([
        _category('Alimentación', limit: 10000, spent: 0),
        ...categories.skip(1),
      ]);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: summary, matching: find.text('S/ 330,02')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: summary, matching: find.text('S/ 331,01')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'long amounts and large text wrap, and a long list can reach the last card',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pumpCategories(tester, AppTheme.light(), [
        _category(
          'Viajes y actividades familiares con un nombre de categoría excepcionalmente largo',
          limit: 9007199254740991,
          spent: 4503599627370495,
          currency: const CurrencyCode('CLF', 'CLF', decimalPrecision: 4),
        ),
        for (var index = 0; index < 12; index++)
          _category('Categoría $index', limit: 10000, spent: 1000),
      ], textScale: 2);

      const fullName =
          'VIAJES Y ACTIVIDADES FAMILIARES CON UN NOMBRE DE CATEGORÍA EXCEPCIONALMENTE LARGO';
      await tester.scrollUntilVisible(find.textContaining('VIAJES'), 160);
      final title = tester.widget<Text>(find.text(fullName));
      final limit = _cardText(fullName, 'CLF 900.719.925.474,0991');
      final balance = _cardText(fullName, 'CLF 450.359.962.737,0496');
      expect(title.maxLines, 2);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(title.data, fullName);
      expect(tester.widget<Text>(limit).overflow, isNot(TextOverflow.ellipsis));
      expect(balance, findsOneWidget);
      expect(find.text('CLF 450.359.962.737,0495'), findsNothing);
      final lastCard = find.text('CATEGORÍA 11');
      expect(lastCard, findsNothing);
      await tester.scrollUntilVisible(lastCard, 300);
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(tester.element(lastCard), alignment: .5);
      await tester.pumpAndSettle();
      expect(lastCard.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('category glyphs keep contrast on light and dark cards', (
    tester,
  ) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final background = theme.cardTheme.color!;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Material(
            color: background,
            child: Column(
              children: [
                for (final color in [null, ...CategoryIconColor.values])
                  CategoryAvatar(
                    name: 'Viajes',
                    icon: CategoryIcon(color: color),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final glyphs = tester.widgetList<Text>(find.text('VI'));
      expect(glyphs.length, CategoryIconColor.values.length + 1);
      for (final glyph in glyphs) {
        expect(
          _contrast(glyph.style!.color!, background),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness}: ${glyph.style!.color} on $background',
        );
      }
      expect(
        find.descendant(
          of: find.byType(CategoryAvatar),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );
    }
  });

  for (final theme in [AppTheme.dark(), AppTheme.light()]) {
    testWidgets(
      'budget rows use the visible gaps, outlined cards and flat surfaces in ${theme.brightness.name}',
      (tester) async {
        const screen = Size(390, 844);
        await tester.binding.setSurfaceSize(screen);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await _pumpCategories(tester, theme, [
          _category('Pareja', limit: 20000, spent: 1950),
          _category('Oficina', limit: 10000, spent: 0),
        ]);

        final first = _card('PAREJA');
        final second = _card('OFICINA');

        for (final card in [first, second]) {
          final rect = tester.getRect(card);
          expect(rect.left, AppTheme.categoryCardSpacing);
          expect(rect.right, screen.width - AppTheme.categoryCardSpacing);
          final surface = tester.widget<Material>(
            find.descendant(of: card, matching: find.byType(Material)).first,
          );
          expect(surface.color, theme.cardTheme.color);
          expect(surface.elevation, 0);
          expect(
            (surface.shape as RoundedRectangleBorder).side,
            BorderSide(color: theme.colorScheme.outlineVariant),
          );
        }

        expect(
          tester.getTopLeft(second).dy - tester.getBottomLeft(first).dy,
          AppTheme.categoryCardSpacing,
        );
      },
    );
  }

  for (final (disableAnimations, reduceMotion) in [
    (false, false),
    (true, false),
    (false, true),
  ]) {
    testWidgets(
      'given disableAnimations=$disableAnimations and reduceMotion=$reduceMotion, the progress meter follows the motion preference',
      (tester) async {
        tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(reduceMotion: reduceMotion);
        addTearDown(
          tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await _pumpCategories(tester, AppTheme.dark(), [
          _category('Viajes', limit: 10000, spent: 3000),
        ], disableAnimations: disableAnimations);
        final card = _card('VIAJES');
        final meter = find.descendant(
          of: card,
          matching: find.byType(FractionallySizedBox),
        );
        double progress() =>
            tester.widget<FractionallySizedBox>(meter).widthFactor!;
        final before = progress();
        final container = ProviderScope.containerOf(tester.element(card));
        final controller =
            container.read(categoriesControllerProvider.notifier)
                as _TestCategoriesController;
        controller.replace([_category('Viajes', limit: 10000, spent: 6000)]);
        await tester.pump();
        final firstFrame = progress();
        await tester.pump(const Duration(milliseconds: 75));
        final middle = progress();
        await tester.pumpAndSettle();
        final after = progress();

        expect(after, greaterThan(before));
        if (disableAnimations || reduceMotion) {
          expect(firstFrame, after);
        } else {
          expect(firstFrame, before);
          expect(middle, inExclusiveRange(before, after));
        }

        controller.replace([_category('Viajes', limit: 10000, spent: 12000)]);
        await tester.pumpAndSettle();
        expect(progress(), 1);
        final fill = tester.widget<ColoredBox>(
          find.descendant(of: meter, matching: find.byType(ColoredBox)),
        );
        expect(fill.color, AppTheme.categoryBudgetDark.exceeded);
      },
    );
  }
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return a >= b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
}

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(Card));

Finder _cardText(String title, String content) =>
    find.descendant(of: _card(title), matching: find.text(content));
Future<void> _pumpCategories(
  WidgetTester tester,
  ThemeData theme,
  List<ExpenseCategory> categories, {
  double textScale = 1,
  bool disableAnimations = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoriesControllerProvider.overrideWith(
          () => _TestCategoriesController(categories),
        ),
      ],
      child: MaterialApp(
        theme: theme,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: const Scaffold(body: CategoriesPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

ExpenseCategory _category(
  String name, {
  required int limit,
  required int spent,
  CurrencyCode currency = CurrencyCode.pen,
  String? icon,
  CategoryBudgetPeriod period = CategoryBudgetPeriod.monthly,
  CategoryBudgetWindow? window,
}) {
  return ExpenseCategory(
    name: name,
    icon: CategoryIcon(name: icon),
    budgetPeriod: period,
    budgetWindow: window,
    currency: currency,
    limit: CategoryLimit(
      amount: limit,
      balance: limit - spent,
      isExceeded: spent > limit,
      usageRatio: limit > 0
          ? (spent / limit).clamp(0.0, 1.0)
          : (spent > 0 ? 1.0 : 0.0),
    ),
    recipientPatterns: const [],
  );
}

class _RolloverRepository implements CategoryRepository {
  _RolloverRepository(this.clock);

  final DateTime Function() clock;
  int loads = 0;

  @override
  Future<CategoryBudgetSnapshot> loadBudget() async {
    loads++;
    final now = ExpenseTimeZone('America/Lima').wallTime(clock());
    return budgetFixture([
      _category(
        'Mercado',
        limit: 50000,
        spent: 0,
        window: CategoryBudgetWindow(
          DateTime.utc(now.year, now.month),
          DateTime.utc(now.year, now.month + 1),
        ),
      ),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestCategoriesController extends CategoriesController {
  _TestCategoriesController(this.categories);

  final List<ExpenseCategory> categories;

  void replace(List<ExpenseCategory> updated) {
    state = AsyncData(budgetFixture(updated));
  }

  @override
  Future<CategoryBudgetSnapshot> build() async => budgetFixture(categories);
}
