import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/router/app_routes.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/category_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('confirms category edits and exits after reverting them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => CategoryFormPage(
                    currency: CurrencyCode.pen,
                    category: ExpenseCategory(
                      name: 'COMIDAS',
                      currency: CurrencyCode.pen,
                      limit: const CategoryLimit(
                        amount: 10000,
                        isExceeded: false,
                        balance: 10000,
                      ),
                      recipientPatterns: const [],
                    ),
                    onSave: (_) async {},
                  ),
                ),
              ),
              child: const Text('Abrir edición'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir edición'));
    await tester.pumpAndSettle();
    final name = find.byType(TextFormField).first;
    await tester.enterText(name, 'CENAS');
    await tester.pump();
    await tester.tap(
      find.byTooltip(
        MaterialLocalizations.of(tester.element(name)).backButtonTooltip,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Se perderán los datos que aún no guardaste.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('CENAS'), findsOneWidget);

    await tester.enterText(name, 'COMIDAS');
    await tester.pump();
    await tester.tap(
      find.byTooltip(
        MaterialLocalizations.of(tester.element(name)).backButtonTooltip,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Abrir edición'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('saves a new category with the rules collapsed and empty', (
    tester,
  ) async {
    CategoryDraft? saved;
    await tester.pumpWidget(
      _app(
        CategoryFormPage(
          currency: CurrencyCode.pen,
          onSave: (category) async => saved = category,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tipo de categoría'), findsNothing);
    expect(find.text('Opcional'), findsNothing);
    expect(find.text('Presupuesto mensual'), findsOneWidget);
    expect(find.text('Periodicidad'), findsOneWidget);
    expect(find.text('Destinatario'), findsNothing);
    expect(find.text('Coincidencias'), findsOneWidget);
    final check = find.byTooltip('Guardar');
    expect(tester.getCenter(check).dx, 400);
    expect(tester.getBottomRight(check).dy, greaterThan(550));

    final name = find.byType(TextFormField).at(0);
    await tester.enterText(name, 'Ocio');
    expect(tester.widget<TextFormField>(name).controller?.text, 'OCIO');
    await tester.pump();
    expect(
      find.descendant(
        of: find.byTooltip('Elegir ícono'),
        matching: find.text('OC'),
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).at(1), '120');
    await tester.tap(check);
    await tester.pumpAndSettle();

    expect(saved?.name, 'OCIO');
    expect(saved?.icon.name, isNull);
    expect(saved?.limit, 12000);
    expect(saved?.recipientPatterns, isEmpty);
    expect(saved?.matching?.isEmpty, isTrue);
  });

  for (final (initial, choice, expected) in [
    (null, 'Transporte', 'transport'),
    ('transport', 'Usar iniciales', null),
    ('unknown_client_icon', null, 'unknown_client_icon'),
  ]) {
    testWidgets('category icon selection persists from $initial to $expected', (
      tester,
    ) async {
      CategoryDraft? saved;
      await tester.pumpWidget(
        _app(
          CategoryFormPage(
            currency: CurrencyCode.pen,
            category: ExpenseCategory(
              name: 'Transporte',
              icon: CategoryIcon(name: initial),
              currency: CurrencyCode.pen,
              limit: const CategoryLimit(
                amount: 10000,
                isExceeded: false,
                balance: 10000,
              ),
              recipientPatterns: const [],
            ),
            onSave: (category) async => saved = category,
          ),
        ),
      );
      await tester.pumpAndSettle();

      if (choice != null) {
        await tester.tap(find.byTooltip('Elegir ícono'));
        await tester.pumpAndSettle();
        final option = find.byTooltip(choice);
        expect(find.byType(SliverGrid), findsOneWidget);
        expect(find.text(choice), findsNothing);
        expect(tester.getSize(option).shortestSide, greaterThanOrEqualTo(48));
        if (choice == 'Transporte') {
          expect(
            find.descendant(
              of: option,
              matching: find.byIcon(Icons.directions_bus_outlined),
            ),
            findsOneWidget,
          );
        } else {
          expect(
            find.descendant(of: option, matching: find.text('TR')),
            findsOneWidget,
          );
        }
        await tester.tap(option);
        await tester.pumpAndSettle();
      } else {
        expect(
          find.descendant(
            of: find.byTooltip('Elegir ícono'),
            matching: find.text('TR'),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(find.byTooltip('Guardar'));
      await tester.pumpAndSettle();
      expect(saved?.name, 'TRANSPORTE');
      expect(saved?.icon.name, expected);
    });
  }

  for (final (initialColor, choice, expectedColor) in [
    (null, 'Turquesa', CategoryIconColor.teal),
    (CategoryIconColor.red, 'Color automático', null),
  ]) {
    testWidgets(
      'changes the optional icon color from $initialColor to $expectedColor',
      (tester) async {
        CategoryDraft? saved;
        await tester.pumpWidget(
          _app(
            CategoryFormPage(
              currency: CurrencyCode.pen,
              category: ExpenseCategory(
                name: 'Transporte',
                icon: CategoryIcon(name: 'transport', color: initialColor),
                currency: CurrencyCode.pen,
                limit: const CategoryLimit(
                  amount: 10000,
                  isExceeded: false,
                  balance: 10000,
                ),
                recipientPatterns: const [],
              ),
              onSave: (category) async => saved = category,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Elegir ícono'));
        await tester.pumpAndSettle();
        expect(find.text('Elegir ícono'), findsNothing);
        expect(find.text('Color'), findsNothing);
        await tester.tap(find.byTooltip('Cambiar color'));
        await tester.pumpAndSettle();
        expect(find.text('Color del ícono'), findsNothing);
        expect(find.text('Ícono'), findsNothing);
        expect(find.byTooltip('Cambiar ícono'), findsOneWidget);

        final option = find.byTooltip(choice);
        final optionGlyph = find.descendant(
          of: option,
          matching: find.byIcon(Icons.directions_bus_outlined),
        );
        final selectedTint = tester.widget<Icon>(optionGlyph).color;
        await tester.tap(option);
        await tester.pumpAndSettle();
        final trigger = find.byTooltip('Elegir ícono');
        final triggerGlyph = find.descendant(
          of: trigger,
          matching: find.byIcon(Icons.directions_bus_outlined),
        );
        expect(tester.widget<Icon>(triggerGlyph).color, selectedTint);
        expect(
          find.descendant(of: trigger, matching: find.byType(DecoratedBox)),
          findsNothing,
        );
        await tester.tap(find.byTooltip('Guardar'));
        await tester.pumpAndSettle();

        expect(saved?.icon.name, 'transport');
        expect(saved?.icon.color, expectedColor);
      },
    );
  }

  testWidgets(
    'opens this month’s expenses by category and returns to the form',
    (tester) async {
      Object? preset;
      final router = GoRouter(
        initialLocation: AppRoutes.home,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const CategoryFormPage(
                      currency: CurrencyCode.pen,
                      category: ExpenseCategory(
                        id: 'travel',
                        name: 'VIAJES',
                        currency: CurrencyCode.pen,
                        limit: CategoryLimit(
                          amount: 10000,
                          isExceeded: false,
                          balance: 10000,
                        ),
                        recipientPatterns: [],
                      ),
                    ),
                  ),
                ),
                child: const Text('Editar'),
              ),
            ),
            routes: [
              GoRoute(
                path: AppRoutes.movementFiltersSegment,
                builder: (context, state) {
                  preset = state.extra;
                  return Scaffold(
                    body: TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Volver'),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _withCurrencies(
          MaterialApp.router(
            routerConfig: router,
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      final filter = find.text('Ver gastos');
      await tester.ensureVisible(filter);
      await tester.tap(filter);
      await tester.pumpAndSettle();

      expect(
        preset,
        isA<MovementFilterPreset>()
            .having((preset) => preset.categoryId, 'category ID', 'travel')
            .having((preset) => preset.categoryName, 'category name', 'VIAJES'),
      );

      await tester.tap(find.text('Volver'));
      await tester.pumpAndSettle();
      expect(find.text('Editar categoría'), findsOneWidget);
    },
  );

  testWidgets('the icon grid scrolls on a short phone with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(const CategoryFormPage(currency: CurrencyCode.pen), textScale: 2),
    );
    await tester.pumpAndSettle();
    final trigger = find.byTooltip('Elegir ícono');
    await tester.tap(trigger);
    await tester.pumpAndSettle();

    final initials = find.byTooltip('Usar iniciales');
    expect(
      find.descendant(of: initials, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    final lastOption = find.byTooltip('Tecnología');
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Elegir ícono')),
      findsNothing,
    );
    expect(MediaQuery.textScalerOf(tester.element(sheet)).scale(18), 36);
    final gridScroll = find.descendant(
      of: sheet,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(lastOption, 150, scrollable: gridScroll);
    expect(tester.getSize(lastOption).shortestSide, greaterThanOrEqualTo(48));
    expect(find.text('Tecnología'), findsNothing);
    await tester.tap(lastOption);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: trigger,
        matching: find.byIcon(Icons.devices_outlined),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('previews the pending recipient text that the check will save', (
    tester,
  ) async {
    CategoryDraft? saved;
    await tester.pumpWidget(
      _app(
        CategoryFormPage(
          currency: CurrencyCode.pen,
          onSave: (category) async => saved = category,
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'Transporte');
    await tester.enterText(find.byType(TextFormField).at(1), '120');
    await tester.tap(find.text('Coincidencias'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Destinatario'));
    await tester.pumpAndSettle();
    final recipient = find.byKey(const ValueKey('recipient text'));
    await tester.ensureVisible(recipient);
    await tester.tap(find.byKey(const ValueKey('recipient operator')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contiene'));
    await tester.pumpAndSettle();
    await tester.enterText(recipient, 'Taxi');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('El destinatario contiene «Taxi»'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Guardar'));
    await tester.pumpAndSettle();
    expect(saved?.recipientPatterns.single.value, 'Taxi');
  });

  testWidgets('saves the selected currency and uses its precision', (
    tester,
  ) async {
    CategoryDraft? saved;
    await tester.pumpWidget(
      _app(
        CategoryFormPage(
          currency: CurrencyCode.fromCode('PEN'),
          onSave: (category) async => saved = category,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PEN · S/'), findsOneWidget);
    expect(find.text('PEN · PEN'), findsNothing);
    final budget = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == 'Presupuesto mensual',
    );
    expect(tester.widget<TextField>(budget).decoration?.prefixText, 'S/ ');

    await tester.tap(find.byType(DesignOptionPicker<CurrencyCode>));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    final title = find.descendant(of: sheet, matching: find.text('Moneda'));
    expect(tester.widget<Text>(title).style?.fontSize, 18);
    expect(
      find.descendant(of: sheet, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ListTile, 'JPY · ¥'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(budget).decoration?.prefixText, '¥ ');
    await tester.enterText(find.byType(TextFormField).at(0), 'Viaje');
    await tester.enterText(find.byType(TextFormField).at(1), '120');
    await tester.tap(find.byTooltip('Guardar'));
    await tester.pumpAndSettle();

    expect(saved?.currency.code, 'JPY');
    expect(saved?.limit, 120);
  });

  testWidgets(
    'given recipient rows, when switching groups, then the editable values are retained',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 800));
      await tester.pumpWidget(
        _app(const CategoryFormPage(currency: CurrencyCode.pen)),
      );
      await tester.pumpAndSettle();

      final budget = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Presupuesto mensual',
      );
      final currency = find.byType(DesignOptionPicker<CurrencyCode>);
      expect(
        tester.widget<Text>(find.text('PEN · S/')).style?.fontWeight,
        FontWeight.normal,
      );
      expect(tester.getTopLeft(currency).dy, tester.getTopLeft(budget).dy);
      expect(
        tester.getCenter(budget).dx,
        lessThan(tester.getCenter(currency).dx),
      );
      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('Destinatario')));
      await tester.pumpAndSettle();

      final operator = find.byKey(const ValueKey('recipient operator'));
      final recipient = find.byKey(const ValueKey('recipient text'));
      expect(
        tester.widget<Text>(find.text('Sin definir')).style?.fontWeight,
        FontWeight.normal,
      );
      await tester.tap(operator);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text('No contiene')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('Contiene')),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(recipient).dy, tester.getTopLeft(operator).dy);
      await tester.enterText(recipient, 'Taxi');
      await tester.ensureVisible(find.text('Agregar coincidencia'));
      await tester.tap(find.text('Agregar coincidencia'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('Días')));
      await tester.tap(find.byKey(const ValueKey('Días')));
      await tester.pumpAndSettle();
      expect(recipient, findsNothing);
      final wednesday = find.byTooltip('miércoles');
      expect(wednesday, findsOneWidget);
      final letter = find.descendant(of: wednesday, matching: find.text('M'));
      expect(tester.widget<Text>(letter).semanticsLabel, 'miércoles');
      final dayButton = find.descendant(
        of: wednesday,
        matching: find.byType(TextButton),
      );
      expect(tester.getSize(dayButton), const Size.square(48));
      expect(
        tester.widget<TextButton>(dayButton).style?.shape?.resolve({}),
        isA<CircleBorder>(),
      );
      await tester.tap(dayButton);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Container>(
              find
                  .descendant(of: dayButton, matching: find.byType(Container))
                  .last,
            )
            .decoration,
        isA<BoxDecoration>().having(
          (decoration) => decoration.color,
          'color',
          AppTheme.calendarSelectionBackground,
        ),
      );

      await tester.ensureVisible(find.byKey(const ValueKey('Monto')));
      await tester.tap(find.byKey(const ValueKey('Monto')));
      await tester.pumpAndSettle();
      expect(wednesday, findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('Destinatario')));
      await tester.tap(find.byKey(const ValueKey('Destinatario')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('amount operator')), findsNothing);
      expect(recipient, findsNWidgets(2));
      expect(find.byType(InputChip), findsNothing);
      expect(
        tester.widget<TextFormField>(recipient.first).initialValue,
        'Taxi',
      );
      await tester.ensureVisible(recipient.first);
      await tester.enterText(recipient.first, 'Metro');
      await tester.pumpAndSettle();
      expect(find.textContaining('contiene «Metro»'), findsOneWidget);
      final remove = find.byTooltip('Eliminar coincidencia');
      await tester.ensureVisible(remove.last);
      await tester.tap(remove.last);
      await tester.pumpAndSettle();
      expect(recipient, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'given amount choices, when selected, then they remain visible above the value',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 800));
      await tester.pumpWidget(
        _app(const CategoryFormPage(currency: CurrencyCode.pen)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('Monto')));
      await tester.pumpAndSettle();

      final operator = find.byKey(const ValueKey('amount operator'));
      for (final label in ['Mayor que', 'Menor que']) {
        await tester.tap(
          find.descendant(of: operator, matching: find.text(label)),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('para ver el resumen'), findsNothing);
        final displayed = find.descendant(
          of: operator,
          matching: find.text(label),
        );
        final paragraph = tester.renderObject<RenderParagraph>(displayed);
        expect(paragraph.didExceedMaxLines, isFalse);
        final amount = find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == 'Monto',
        );
        expect(
          tester.getTopLeft(amount).dy,
          greaterThan(tester.getBottomLeft(operator).dy),
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'given a range, when the screen narrows, then fields remain below the choices',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 800));
      await tester.pumpWidget(
        _app(const CategoryFormPage(currency: CurrencyCode.pen)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('Monto')));
      await tester.pumpAndSettle();
      final operator = find.byKey(const ValueKey('amount operator'));
      await tester.tap(
        find.descendant(of: operator, matching: find.text('Entre')),
      );
      await tester.pumpAndSettle();

      Finder amount(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == label,
      );
      final lower = amount('Desde');
      final upper = amount('Hasta');
      expect(
        tester.getTopLeft(lower).dy,
        greaterThan(tester.getBottomLeft(operator).dy),
      );
      expect(
        tester.getCenter(find.text('y')).dx,
        greaterThan(tester.getCenter(lower).dx),
      );
      expect(
        tester.getCenter(find.text('y')).dx,
        lessThan(tester.getCenter(upper).dx),
      );
      expect(find.text('Comparar monto'), findsNothing);

      await tester.enterText(lower, '20');
      await tester.pump();
      expect(tester.widget<TextField>(upper).decoration?.errorText, isNull);
      await tester.enterText(upper, '10');
      await tester.pump();
      expect(tester.widget<TextField>(upper).decoration?.errorText, isNotNull);
      expect(tester.widget<TextField>(lower).decoration?.errorText, isNull);
      await tester.enterText(lower, '8');
      await tester.pump();
      expect(tester.widget<TextField>(upper).decoration?.errorText, isNull);

      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(lower).dy,
        greaterThan(tester.getBottomLeft(operator).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'given incomplete conditions, when leaving their section, then only incomplete values reset',
    (tester) async {
      await tester.pumpWidget(
        _app(const CategoryFormPage(currency: CurrencyCode.pen)),
      );
      await tester.pumpAndSettle();

      Future<void> tapAndSettle(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Finder choice(String group, String label) => find.descendant(
        of: find.byKey(ValueKey(group)),
        matching: find.widgetWithText(ChoiceChip, label),
      );

      Finder amount(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == label,
      );

      final matches = find.text('Coincidencias');
      final amountGroup = find.byKey(const ValueKey('Monto'));
      final timeGroup = find.byKey(const ValueKey('Horario del gasto'));
      await tapAndSettle(matches);
      await tapAndSettle(amountGroup);
      await tapAndSettle(choice('amount operator', 'Entre'));
      await tester.enterText(amount('Desde'), '10');
      await tapAndSettle(timeGroup);
      await tapAndSettle(amountGroup);
      expect(
        tester
            .widget<ChoiceChip>(choice('amount operator', 'Sin definir'))
            .selected,
        isTrue,
      );
      expect(amount('Desde'), findsNothing);

      await tapAndSettle(choice('amount operator', 'Mayor que'));
      await tester.enterText(amount('Monto'), '10');
      await tapAndSettle(timeGroup);
      await tapAndSettle(choice('time operator', 'Después de'));
      expect(
        find.widgetWithIcon(OutlinedButton, Icons.schedule),
        findsOneWidget,
      );
      await tapAndSettle(matches);
      await tapAndSettle(matches);
      expect(
        tester
            .widget<ChoiceChip>(choice('time operator', 'Sin definir'))
            .selected,
        isTrue,
      );
      expect(find.widgetWithIcon(OutlinedButton, Icons.schedule), findsNothing);

      await tapAndSettle(amountGroup);
      expect(
        tester
            .widget<ChoiceChip>(choice('amount operator', 'Mayor que'))
            .selected,
        isTrue,
      );
      expect(tester.widget<TextField>(amount('Monto')).controller!.text, '10');
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'summarizes existing nested rules and reveals each group on demand',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const CategoryFormPage(
            currency: CurrencyCode.pen,
            category: ExpenseCategory(
              currency: CurrencyCode.pen,
              name: 'Transporte',
              limit: CategoryLimit(
                amount: 12000,
                isExceeded: false,
                balance: 0,
              ),
              recipientPatterns: [
                RecipientPattern(
                  code: RecipientPatternCode.contains,
                  value: 'Taxi',
                ),
                RecipientPattern(
                  code: RecipientPatternCode.contains,
                  value: 'Pago',
                ),
                RecipientPattern(
                  code: RecipientPatternCode.notContains,
                  value: 'Tienda',
                ),
              ],
              matching: CategoryMatching(
                amount: CategoryAmountCondition(
                  operator: AmountMatchOperator.between,
                  value: 600,
                  upperValue: 1000,
                ),
                time: CategoryTimeCondition(
                  operator: TimeMatchOperator.between,
                  value: 22 * 60,
                  upperValue: 2 * 60,
                ),
                days: {DateTime.monday, DateTime.wednesday},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Destinatario · Monto · Horario del gasto · Días'),
        findsNothing,
      );
      expect(find.textContaining('contiene «Taxi»'), findsNothing);
      expect(find.text('Destinatario'), findsNothing);

      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();
      expect(
        find.text('La categoría se aplica automáticamente al gasto cuando:'),
        findsOneWidget,
      );
      expect(find.textContaining('contiene «Taxi» o «Pago»'), findsOneWidget);
      expect(find.textContaining('«Tienda»'), findsOneWidget);
      expect(find.textContaining('El monto está entre'), findsOneWidget);
      await tester.ensureVisible(find.text('Ocultar resumen'));
      await tester.tap(find.text('Ocultar resumen'));
      await tester.pumpAndSettle();
      expect(find.textContaining('El monto está entre'), findsNothing);
      await tester.ensureVisible(find.text('Mostrar resumen'));
      await tester.tap(find.text('Mostrar resumen'));
      await tester.pumpAndSettle();
      expect(find.textContaining('El monto está entre'), findsOneWidget);
      expect(find.textContaining('del día siguiente'), findsOneWidget);
      expect(find.textContaining('lunes o miércoles'), findsOneWidget);
      expect(find.text('Destinatario'), findsOneWidget);
      expect(find.byKey(const ValueKey('recipient text')), findsNothing);
      await tester.ensureVisible(find.text('Destinatario'));
      await tester.tap(find.text('Destinatario'));
      await tester.pumpAndSettle();
      final fields = find.byKey(const ValueKey('recipient text'));
      expect(fields, findsNWidgets(3));
      await tester.ensureVisible(fields.at(1));
      await tester.enterText(fields.at(1), 'Peaje');
      await tester.pumpAndSettle();
      expect(find.textContaining('«Peaje»'), findsOneWidget);
      final schedule = find.byKey(const ValueKey('Horario del gasto'));
      await tester.ensureVisible(schedule);
      await tester.tap(schedule);
      await tester.pumpAndSettle();
      final operator = find.byKey(const ValueKey('time operator'));
      final clock = find.widgetWithIcon(OutlinedButton, Icons.schedule).first;
      expect(
        tester.getTopLeft(clock).dy,
        greaterThan(tester.getBottomLeft(operator).dy),
      );
    },
  );
}

Widget _withCurrencies(Widget app) => ProviderScope(
  overrides: [
    currenciesProvider.overrideWith(
      (ref) => [
        CurrencyCode.pen,
        const CurrencyCode('JPY', '¥', decimalPrecision: 0),
      ],
    ),
  ],
  child: app,
);

Widget _app(Widget page, {double textScale = 1}) => _withCurrencies(
  MaterialApp(
    theme: AppTheme.dark(),
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: page,
  ),
);
