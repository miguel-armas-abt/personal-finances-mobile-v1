import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/categories_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

void main() {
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

  testWidgets(
    'given category budgets, each state shows the appropriate amounts in its card',
    (tester) async {
      await _pumpCategories(tester, AppTheme.dark(), [
        _category('Pareja', limit: 20000, spent: 1950),
        _category('Entretenimiento', limit: 10000, spent: 22248),
        _category('Oficina', limit: 10000, spent: 0),
        _category('Hogar', limit: 10000, spent: 10000),
      ]);

      final limit = _cardText('PAREJA', 'S/ 200,00');
      final spent = _cardText('PAREJA', 'S/ 19,50');
      final balance = _cardText('PAREJA', 'S/ 180,50');
      expect(
        tester.getCenter(limit).dx,
        greaterThan(tester.getCenter(find.text('PAREJA')).dx),
      );
      expect(tester.getCenter(limit).dy, lessThan(tester.getCenter(spent).dy));
      expect(
        tester.getCenter(spent).dx,
        lessThan(tester.getCenter(balance).dx),
      );
      expect(
        tester.getCenter(spent).dy,
        closeTo(tester.getCenter(balance).dy, 0.01),
      );
      final meter = find.descendant(
        of: _card('PAREJA'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AnimatedContainer &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color != null,
        ),
      );
      expect(tester.getSize(meter).height, AppTheme.categoryBudgetBarHeight);
      final gradients = find.descendant(
        of: find.byType(Card),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).gradient != null,
        ),
      );
      expect(gradients, findsNothing);
      expect(
        find.descendant(of: meter, matching: find.byType(FractionallySizedBox)),
        findsNothing,
      );
      expect(_cardText('ENTRETENIMIENTO', '+S/ 122,48'), findsOneWidget);
      expect(_cardText('ENTRETENIMIENTO', 'S/ 222,48'), findsNothing);
      expect(_cardText('OFICINA', 'S/ 100,00'), findsOneWidget);
      expect(_cardText('OFICINA', 'S/ 0,00'), findsNothing);
      expect(_cardText('HOGAR', 'S/ 100,00'), findsNWidgets(2));
      expect(_cardText('HOGAR', 'S/ 0,00'), findsNothing);

      final belowBudget = find.bySemanticsLabel(
        RegExp(r'Gastado S/ 19,50 de S/ 200,00'),
      );
      final aboveBudget = find.bySemanticsLabel(
        RegExp(r'Gastado S/ 222,48 de S/ 100,00'),
      );
      expect(tester.getSemantics(belowBudget).value, 'Disponible S/ 180,50');
      expect(tester.getSemantics(aboveBudget).value, 'Excedido por S/ 122,48');
    },
  );

  testWidgets(
    'given large text and long four-decimal amounts, both labels fit in the compact bar',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await _pumpCategories(tester, AppTheme.light(), [
        _category(
          'Viajes',
          limit: 9007199254740991,
          spent: 4503599627370495,
          currency: const CurrencyCode('CLF', 'CLF', decimalPrecision: 4),
        ),
      ], textScale: 2);

      final limit = find.text('CLF 900.719.925.474,0991');
      final spent = find.text('CLF 450.359.962.737,0495');
      final balance = find.text('CLF 450.359.962.737,0496');
      expect(limit, findsOneWidget);
      expect(spent, findsOneWidget);
      expect(balance, findsOneWidget);
      expect(
        tester.getBottomLeft(spent).dy,
        lessThan(tester.getTopLeft(balance).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'budget labels meet WCAG contrast on solid fills and animated colors',
    () {
      for (final palette in [
        AppTheme.categoryBudgetDark,
        AppTheme.categoryBudgetLight,
      ]) {
        final tones = [palette.spent, palette.remaining, palette.exceeded];
        for (final tone in tones) {
          expect(
            _contrast(tone.foreground, tone.background),
            greaterThanOrEqualTo(4.5),
          );
        }

        for (var frame = 0; frame <= 100; frame++) {
          final background = Color.lerp(
            palette.spent.background,
            palette.exceeded.background,
            frame / 100,
          )!;
          expect(
            _contrast(palette.spent.foreground, background),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrast(palette.exceeded.foreground, background),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
    },
  );

  test('category initials remain legible on both lilac surfaces', () {
    for (final avatar in [
      AppTheme.categoryAvatarLight,
      AppTheme.categoryAvatarDark,
    ]) {
      expect(
        _contrast(avatar.foreground, avatar.background),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  for (final theme in [AppTheme.dark(), AppTheme.light()]) {
    testWidgets(
      'budget rows use the shared finance insets and flat card surface in ${theme.brightness.name}',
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
        final limit = _cardText('PAREJA', 'S/ 200,00');
        final limitLabel = tester.widget<Text>(limit);
        expect(limitLabel.textAlign, TextAlign.end);
        expect(
          limitLabel.style,
          Theme.of(
            tester.element(limit),
          ).textTheme.titleMedium?.copyWith(fontSize: 13),
        );
        expect(tester.getTopRight(first).dx - tester.getTopRight(limit).dx, 13);
        expect(
          find.descendant(
            of: first,
            matching: find.byIcon(Icons.chevron_right),
          ),
          findsNothing,
        );
        expect(find.text('Aplicar categorías'), findsNothing);

        for (final card in [first, second]) {
          final rect = tester.getRect(card);
          expect(rect.left, AppTheme.calendarItemSpacing);
          expect(rect.right, screen.width - AppTheme.calendarItemSpacing);
          final surface = tester.widget<Material>(
            find.descendant(of: card, matching: find.byType(Material)).first,
          );
          expect(surface.color, theme.cardTheme.color);
          expect(surface.elevation, 0);
          expect(
            (surface.shape as RoundedRectangleBorder).side,
            BorderSide.none,
          );
        }

        expect(
          tester.getTopLeft(second).dy - tester.getBottomLeft(first).dy,
          AppTheme.calendarItemSpacing,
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
      'given disableAnimations=$disableAnimations and reduceMotion=$reduceMotion, the divider follows the motion preference',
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
        final divider = find.descendant(
          of: card,
          matching: find.byType(PositionedDirectional),
        );
        double dividerWidth() =>
            tester.widget<PositionedDirectional>(divider).width!;
        final before = dividerWidth();
        final container = ProviderScope.containerOf(tester.element(card));
        final controller =
            container.read(categoriesControllerProvider.notifier)
                as _TestCategoriesController;
        controller.replace([_category('Viajes', limit: 10000, spent: 6000)]);
        await tester.pump();
        final firstFrame = dividerWidth();
        await tester.pump(const Duration(milliseconds: 75));
        final middle = dividerWidth();
        await tester.pumpAndSettle();
        final after = dividerWidth();

        expect(after, greaterThan(before));
        if (disableAnimations || reduceMotion) {
          expect(firstFrame, after);
        } else {
          expect(firstFrame, before);
          expect(middle, inExclusiveRange(before, after));
        }

        final meter = find.descendant(
          of: card,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is AnimatedContainer &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color != null,
          ),
        );
        Color? paintedColor() {
          final surface = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: meter,
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is DecoratedBox &&
                        widget.decoration is BoxDecoration &&
                        (widget.decoration as BoxDecoration).color != null,
                  ),
                )
                .first,
          );
          return (surface.decoration as BoxDecoration).color;
        }

        final exceededColor = AppTheme.categoryBudgetDark.exceeded.background;
        controller.replace([_category('Viajes', limit: 10000, spent: 12000)]);
        await tester.pump();
        expect(paintedColor(), exceededColor);

        controller.replace([_category('Viajes', limit: 10000, spent: 10000)]);
        await tester.pump();
        final firstColor = paintedColor();
        await tester.pump(const Duration(milliseconds: 80));
        final middleColor = paintedColor();
        await tester.pumpAndSettle();
        final finalColor = paintedColor();
        expect(finalColor, AppTheme.categoryBudgetDark.spent.background);

        if (disableAnimations || reduceMotion) {
          expect(firstColor, finalColor);
        } else {
          expect(firstColor, exceededColor);
          expect(middleColor, isNot(exceededColor));
          expect(middleColor, isNot(finalColor));
        }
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
}) {
  return ExpenseCategory(
    name: name,
    currency: currency,
    limit: CategoryLimit(
      amount: limit,
      balance: limit - spent,
      isExceeded: spent > limit,
    ),
    recipientPatterns: const [],
  );
}

class _TestCategoriesController extends CategoriesController {
  _TestCategoriesController(this.categories);

  final List<ExpenseCategory> categories;

  void replace(List<ExpenseCategory> updated) {
    state = AsyncData(updated);
  }

  @override
  Future<List<ExpenseCategory>> build() async => categories;
}
