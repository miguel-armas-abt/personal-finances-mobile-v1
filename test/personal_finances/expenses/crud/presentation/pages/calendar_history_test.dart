import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_analysis.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_analysis_repository.dart';
import '../../../../../fixtures/budget_snapshot.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_frequency.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/gmail_movement_importer.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/controllers/loans_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/router/app_router.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_bottom_navigation.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/categories_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/analysis_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/calendar_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/movement_tile.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  testWidgets('calendar displays income and expense in the same month', (
    tester,
  ) async {
    final repository = _HistoryRepository(includeIncome: true);
    await _open(tester, repository, months: 0);

    expect(find.text('Salario recibido'), findsOneWidget);
    expect(find.text('Expense 1'), findsOneWidget);
    expect(find.text('Ingresos'), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.trending_up)).color,
      AppTheme.calendarIncomeSummaryAccent,
    );

    expect(find.text('Gastos'), findsOneWidget);
  });

  testWidgets(
    'loan conversion precedes category and keeps the comment editable',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0);
      await tester.tap(find.byType(MovementTile).first);
      await tester.pumpAndSettle();

      final loanSwitch = find.widgetWithText(SwitchListTile, 'Prestar dinero');
      final category = find.text('Categoría');
      await tester.ensureVisible(loanSwitch);
      expect(
        tester.getTopLeft(loanSwitch).dy,
        lessThan(tester.getTopLeft(category).dy),
      );
      await tester.tap(loanSwitch);
      await tester.pumpAndSettle();
      expect(category, findsNothing);

      final comment = find.widgetWithText(TextFormField, 'Comentario');
      await tester.ensureVisible(comment);
      expect(tester.widget<TextFormField>(comment).enabled, isTrue);
      await tester.enterText(comment, 'Acuerdo renovable');
      expect(find.text('Acuerdo renovable'), findsOneWidget);
    },
  );

  testWidgets(
    'an edited expense shows no payment option without a compatible loan',
    (tester) async {
      await _open(
        tester,
        _HistoryRepository(),
        months: 0,
        loadLoans: () async => [
          _loan('Given', LoanSide.receivable),
          _loan('Paid', LoanSide.payable, isPaid: true),
          _loan(
            'Different currency',
            LoanSide.payable,
            currency: const CurrencyCode('USD', r'$'),
          ),
          _loan('Later', LoanSide.payable, date: DateTime.utc(2026, 2)),
        ],
      );
      await tester.tap(find.byType(MovementTile).first);
      await tester.pumpAndSettle();

      expect(find.text('Prestar dinero'), findsOneWidget);
      expect(find.text('Abonar a un préstamo recibido'), findsNothing);
    },
  );

  testWidgets(
    'new income offers a received payment for loans given, including overdue loans',
    (tester) async {
      final pending = Completer<List<Loan>>();
      await _open(
        tester,
        _HistoryRepository(),
        months: 0,
        page: const MovementFormPage(direction: CashFlowDirection.income),
        loadLoans: () => pending.future,
      );
      final link = find.text('Vincular un abono recibido');
      expect(find.text('Recibir dinero prestado'), findsOneWidget);
      expect(link, findsNothing);

      pending.complete([
        _loan(
          'Ana',
          LoanSide.receivable,
          currency: const CurrencyCode('USD', r'$'),
        ),
        _loan('Luis', LoanSide.payable),
      ]);
      await tester.pumpAndSettle();
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.text('¿De qué préstamo recibiste el abono?'), findsOneWidget);
      expect(find.textContaining('Luis'), findsNothing);
      await tester.tap(find.textContaining('Ana'));
      await tester.pumpAndSettle();
      expect(find.text('Quitar vínculo'), findsOneWidget);
      expect(link, findsNothing);
      await tester.tap(find.text('Quitar vínculo'));
      await tester.pumpAndSettle();
      expect(link, findsOneWidget);
    },
  );

  testWidgets(
    'an undated Gmail expense preserves its missing date and recipient',
    (tester) async {
      final repository = _HistoryRepository(undated: true);
      await _open(tester, repository, months: 0);

      expect(repository.searches.single.includeUndated, isTrue);
      expect(find.text('Sin definir'), findsOneWidget);
      await tester.tap(find.byType(MovementTile).first);
      await tester.pumpAndSettle();

      expect(find.text('Sin definir'), findsWidgets);
      final recipient = find.widgetWithText(TextFormField, 'Destinatario');
      expect(recipient, findsOneWidget);
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: recipient,
                matching: find.byType(EditableText),
              ),
            )
            .readOnly,
        isTrue,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Comentario'),
        'Comentario editado',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Guardar'));
      await tester.pumpAndSettle();
      expect(repository.updated?.comments, 'Comentario editado');
      expect(repository.updated?.date, isNull);
    },
  );

  testWidgets(
    'given history when scrolling then the month, total and chart follow',
    (tester) async {
      final repository = _HistoryRepository();
      await _open(tester, repository, months: 2);

      expect(find.text('ENE'), findsOneWidget);
      expect(find.text('FEB'), findsNothing);
      final amount = find.text('- S/0,30');
      expect(amount, findsOneWidget);
      expect(
        tester.widget<Text>(amount).style?.color,
        AppTheme.calendarExpenseSummaryAccent,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.trending_down)).color,
        AppTheme.calendarExpenseSummaryAccent,
      );
      final nextLandscape = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.image == true &&
            widget.properties.label == 'Diciembre 2025',
      );
      expect(
        tester.getTopLeft(nextLandscape).dy -
            tester.getBottomLeft(find.byType(MovementTile).last).dy,
        AppTheme.calendarItemSpacing + AppTheme.calendarMonthSectionSpacing,
      );
      expect(repository.searches.single.from, DateTime.utc(2026, 1, 1, 5));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -330));
      await tester.pumpAndSettle();
      expect(find.text('- S/3,00'), findsOneWidget);
      expect(
        repository.searches.where((query) => query.from?.month == 12),
        hasLength(2),
      );
      expect(
        repository.searches.last.to,
        DateTime.utc(2026, 1, 1, 4, 59, 59, 999),
      );
      final strip = find.byType(PageView);
      expect(
        tester.getCenter(find.text('DIC')).dx,
        closeTo(tester.getCenter(strip).dx, 0.01),
      );

      final summary = find
          .ancestor(of: find.text('Gastos'), matching: find.byType(InkWell))
          .first;
      final summaryHeight = tester.getSize(summary).height;
      final chart = find.byType(AnalysisPage);
      await tester.tap(summary);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        tester.getRect(chart).height,
        inExclusiveRange(summaryHeight, 640.0),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnalysisPage>(chart).initialMonth,
        DateTime(2025, 12),
      );
      expect(find.text('40%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.getRect(chart).height, lessThan(640));
      await tester.pumpAndSettle();
      expect(chart, findsNothing);
      expect(find.text('- S/3,00'), findsOneWidget);
    },
  );

  testWidgets(
    'given a historical limit when swiping then only allowed months appear',
    (tester) async {
      final repository = _HistoryRepository();
      await _open(tester, repository, months: 1, locale: const Locale('en'));
      final strip = find.byType(PageView);

      await tester.drag(strip, const Offset(90, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('DEC')).dx,
        closeTo(tester.getCenter(strip).dx, 0.01),
      );
      expect(find.text('NOV'), findsNothing);
      expect(find.text('- S/3.00'), findsOneWidget);

      await tester.drag(strip, const Offset(-90, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('JAN')).dx,
        closeTo(tester.getCenter(strip).dx, 0.01),
      );
      expect(find.text('FEB'), findsNothing);
      expect(find.text('- S/0.30'), findsOneWidget);
    },
  );

  testWidgets(
    'given the default window when reaching the end then the twelfth prior month is selected',
    (tester) async {
      await _open(
        tester,
        _HistoryRepository(),
        months: AppConfig.defaultExpenseHistoryMonths,
      );
      final scrollView = find.byType(CustomScrollView);
      final scroll = tester.widget<CustomScrollView>(scrollView).controller!;
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gastos'));
      await tester.pumpAndSettle();
      final chart = tester.widget<AnalysisPage>(find.byType(AnalysisPage));
      expect(chart.initialMonth, DateTime(2025, 1));
    },
  );

  testWidgets(
    'given empty expenses and an unavailable total when loaded then both states remain visible',
    (tester) async {
      await _open(
        tester,
        _HistoryRepository(empty: true, totalsUnavailable: true),
        months: 0,
      );
      expect(find.text('ENE'), findsOneWidget);
      expect(find.text('DIC'), findsNothing);
      final emptyMonth = find.text('Sin gastos este mes');
      expect(emptyMonth, findsOneWidget);
      final message = tester.widget<Text>(emptyMonth);
      expect(message.textAlign, TextAlign.center);
      expect(message.style?.fontWeight, FontWeight.w400);
      expect(
        message.style?.color,
        Theme.of(tester.element(emptyMonth)).colorScheme.onSurfaceVariant,
      );
      expect(
        find.ancestor(of: emptyMonth, matching: find.byType(Card)),
        findsNothing,
      );
      expect(
        find.text('Aquí aparecerán únicamente los días con gastos.'),
        findsNothing,
      );
      final unavailableTotal = find.text('Total no disponible');
      expect(unavailableTotal, findsOneWidget);
      expect(
        tester.widget<Text>(unavailableTotal).style?.color,
        AppTheme.calendarArtText,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('a month with totals and missing rows offers to retry', (
    tester,
  ) async {
    await _open(tester, _HistoryRepository(empty: true), months: 0);

    expect(find.text('Sin gastos este mes'), findsNothing);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets(
    'given motion enabled when scrolling then only the artwork moves relative to its fade',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 1);
      final imageMasks = find.byType(ShaderMask);
      expect(imageMasks, findsNWidgets(2));
      expect(
        tester
            .widgetList<ShaderMask>(imageMasks)
            .every((mask) => mask.blendMode == BlendMode.dstIn),
        isTrue,
      );
      final firstMask = imageMasks.first;
      final firstArt = find.descendant(
        of: firstMask,
        matching: find.byType(SvgPicture),
      );
      final label = find.text('Enero 2026');
      double relativeTop(Finder finder) =>
          tester.getTopLeft(finder).dy - tester.getTopLeft(firstMask).dy;
      final artworkBefore = relativeTop(firstArt);
      final labelBefore = relativeTop(label);

      final controller = tester
          .widget<CustomScrollView>(find.byType(CustomScrollView))
          .controller!;
      controller.jumpTo(40);
      await tester.pump();

      expect(
        relativeTop(firstArt) - artworkBefore,
        inInclusiveRange(8.0, 10.0),
      );
      expect(relativeTop(label), closeTo(labelBefore, 0.01));
    },
  );

  testWidgets(
    'given reduced motion when scrolling then the artwork stays static and still fades',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 1, reduceMotion: true);
      final masks = find.byType(ShaderMask);
      expect(masks, findsNWidgets(2));
      expect(
        find.descendant(of: masks, matching: find.byType(Flow)),
        findsNothing,
      );
      expect(
        tester
            .widgetList<ShaderMask>(masks)
            .every((mask) => mask.blendMode == BlendMode.dstIn),
        isTrue,
      );
    },
  );

  testWidgets(
    'given an expense when tapped then its tile expands directly into its prefilled edit form and returns',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0);
      final tile = find.byType(MovementTile);
      final editForm = find.byType(MovementFormPage);
      final tileHeight = tester.getSize(tile).height;
      expect(
        find.ancestor(of: tile, matching: find.byType(OpenContainer<void>)),
        findsOneWidget,
      );

      await tester.tap(tile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final animatedHeight = tester.getRect(editForm).height;
      expect(animatedHeight, greaterThan(tileHeight));
      expect(animatedHeight, lessThan(640));
      await tester.pumpAndSettle();
      expect(find.text('Editar gasto'), findsOneWidget);
      expect(find.text('Detalle del gasto'), findsNothing);
      expect(find.text('Actualiza los datos del movimiento'), findsNothing);

      final amount = find.widgetWithText(TextFormField, 'Monto');
      expect(tester.widget<TextFormField>(amount).controller?.text, '0.20');
      final saveButton = find.byTooltip('Guardar');
      expect(
        find.descendant(of: saveButton, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      expect(tester.getCenter(saveButton).dx, closeTo(195, .01));
      expect(tester.getSize(saveButton), const Size.square(56));
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.getRect(editForm).height, lessThan(640));
      await tester.pumpAndSettle();
      expect(editForm, findsNothing);
      expect(tile, findsOneWidget);
    },
  );

  testWidgets(
    'given reduced motion when tapping an expense then the edit form opens without expansion',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0, reduceMotion: true);
      expect(find.byType(OpenContainer<void>), findsNothing);
      await tester.tap(find.byType(MovementTile));
      await tester.pumpAndSettle();
      expect(find.text('Editar gasto'), findsOneWidget);
      expect(find.text('Detalle del gasto'), findsNothing);
      expect(find.text('Actualiza los datos del movimiento'), findsNothing);
    },
  );

  testWidgets('edit controls stay inline at 320 px with scaled text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(
      tester,
      _HistoryRepository(),
      months: 0,
      width: 320,
      textScale: 1.6,
    );
    final fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    final fabBackground =
        fab.backgroundColor ??
        Theme.of(
          tester.element(find.byType(FloatingActionButton)),
        ).floatingActionButtonTheme.backgroundColor;
    await tester.tap(find.byType(MovementTile));
    await tester.pumpAndSettle();

    final amount = tester.getRect(find.widgetWithText(TextFormField, 'Monto'));
    final currency = tester.getRect(
      find.byType(DesignOptionPicker<CurrencyCode>),
    );
    final date = tester.getRect(find.widgetWithText(ListTile, 'Fecha'));
    final time = tester.getRect(find.widgetWithText(ListTile, 'Hora'));
    expect(amount.top, currency.top);
    expect(amount.right, lessThan(currency.left));
    expect(date.top, time.top);
    expect(date.right, lessThan(time.left));
    expect(find.text('Moneda'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Moneda')), findsWidgets);

    final saveSurface = find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Guardar',
      ),
      matching: find.byType(Material),
    );
    expect(tester.widget<Material>(saveSurface).color, fabBackground);
    expect(fabBackground, AppTheme.actionBlue);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets(
    'editing selects a defined category and saves back to the calendar',
    (tester) async {
      final repository = _HistoryRepository(
        updateGate: Completer<void>(),
        expenseDateOffset: const Duration(
          days: 2,
          hours: 14,
          minutes: 20,
          seconds: 31,
        ),
      );
      final categories = _CategoryRepository(failFirstLoad: true);
      await _open(
        tester,
        repository,
        months: 0,
        categoryRepository: categories,
      );
      await tester.tap(find.byType(MovementTile));
      await tester.pumpAndSettle();

      expect(find.text('No pudimos cargar tus categorías'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(categories.loads, 2);

      final categoryField = find.byKey(
        const ValueKey('expense category picker'),
      );
      await tester.ensureVisible(categoryField);
      await tester.tap(categoryField);
      await tester.pumpAndSettle();
      expect(find.text('ALIMENTACIÓN'), findsWidgets);
      await tester.tap(find.text('TRANSPORTE').last);
      await tester.pumpAndSettle();
      final comment = find.widgetWithText(TextFormField, 'Comentario');
      await tester.ensureVisible(comment);
      await tester.enterText(comment, 'Viaje a Cañete · menú y café');
      await tester.pumpAndSettle();

      tester.testTextInput.hide();
      final date = find.widgetWithText(ListTile, 'Fecha');
      final time = find.widgetWithText(ListTile, 'Hora');
      await tester.ensureVisible(date);
      await tester.pumpAndSettle();
      Text subtitle(Finder tile) =>
          tester.widget<ListTile>(tile).subtitle! as Text;
      final oldDate = subtitle(date).data;
      final oldTime = subtitle(time).data;
      await tester.tap(date);
      await tester.pumpAndSettle();
      final dateDialog = find.byType(DatePickerDialog);
      await tester.tap(
        find.descendant(of: dateDialog, matching: find.text('4')),
      );
      await tester.tap(
        find.text(
          MaterialLocalizations.of(tester.element(dateDialog)).okButtonLabel,
        ),
      );
      await tester.pumpAndSettle();
      expect(subtitle(date).data, isNot(oldDate));
      expect(subtitle(time).data, oldTime);
      expect(find.byType(TimePickerDialog), findsNothing);

      final newDate = subtitle(date).data;
      await tester.tap(time);
      await tester.pumpAndSettle();
      final timeDialog = find.byType(TimePickerDialog);
      expect(
        tester.widget<TimePickerDialog>(timeDialog).initialTime,
        const TimeOfDay(hour: 14, minute: 20),
      );
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final timeInputs = find.descendant(
        of: timeDialog,
        matching: find.byType(TextField),
      );
      await tester.enterText(timeInputs.first, '15');
      await tester.enterText(timeInputs.last, '35');
      await tester.tap(
        find.text(
          MaterialLocalizations.of(tester.element(timeDialog)).okButtonLabel,
        ),
      );
      await tester.pumpAndSettle();
      expect(subtitle(date).data, newDate);
      expect(subtitle(time).data, isNot(oldTime));

      final searches = repository.searches.length;
      await tester.tap(find.byTooltip('Guardar'));
      await tester.pump();
      expect(repository.updated?.categoryId, '507f1f77bcf86cd799439001');
      expect(repository.updated?.comments, 'Viaje a Cañete · menú y café');
      expect(repository.updated?.date, DateTime.utc(2026, 1, 4, 20, 35));
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is IconButton && widget.tooltip == 'Guardando…',
              ),
            )
            .onPressed,
        isNull,
      );
      expect(find.byType(MovementFormPage), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      repository.updateGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(MovementFormPage), findsNothing);
      expect(find.byType(MovementTile), findsOneWidget);
      expect(repository.searches.length, greaterThan(searches));
    },
  );

  testWidgets(
    'editing an unidentified currency keeps its correction guidance',
    (tester) async {
      final repository = _HistoryRepository(unknownCurrency: true);
      await _open(tester, repository, months: 0);
      await tester.tap(find.byType(MovementTile));
      await tester.pumpAndSettle();

      expect(
        find.text('Completa el monto y selecciona la moneda correcta'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Selecciona una moneda.'), findsOneWidget);
      expect(repository.updated, isNull);
    },
  );

  testWidgets('deleting a prefilled expense requires confirmation', (
    tester,
  ) async {
    final repository = _HistoryRepository();
    await _open(tester, repository, months: 0);
    await tester.tap(find.byType(MovementTile));
    await tester.pumpAndSettle();

    final delete = find.byTooltip('Eliminar gasto');
    expect(
      find.ancestor(of: delete, matching: find.byType(AppBar)),
      findsOneWidget,
    );
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repository.deletedId, isNull);
    expect(find.byType(MovementFormPage), findsOneWidget);

    await tester.tap(delete);
    await tester.pumpAndSettle();
    final confirm = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, 'Eliminar'),
    );
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(repository.deletedId, '1');
    expect(find.byType(MovementFormPage), findsNothing);
    expect(find.byType(MovementTile), findsNothing);
  });

  testWidgets(
    'given reduced motion when tapping the summary then analysis opens for the selected month without expansion',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 1, reduceMotion: true);
      await tester.tap(find.text('DIC'));
      await tester.pumpAndSettle();
      expect(find.byType(OpenContainer<void>), findsNothing);
      await tester.tap(find.text('Gastos'));
      await tester.pumpAndSettle();
      final analysis = tester.widget<AnalysisPage>(find.byType(AnalysisPage));
      expect(analysis.initialMonth, DateTime(2025, 12));
    },
  );

  testWidgets(
    'given Calendar, when tapping add, then the trigger spins and opens the creation menu',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0);
      final trigger = find.byTooltip('Abrir menú de creación');
      expect(find.byTooltip('Nueva categoría'), findsNothing);
      await tester.tap(trigger);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      final rotation = find.ancestor(
        of: find.byTooltip('Cerrar menú de creación'),
        matching: find.byType(RotationTransition),
      );
      expect(
        tester.widget<RotationTransition>(rotation).turns.value,
        inExclusiveRange(0, 1),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MovementFormPage), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Categoría'), findsNothing);
      await tester.tap(find.byTooltip('Cerrar menú de creación'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo gasto'), findsNothing);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Gastos'));
      await tester.pumpAndSettle();
      expect(find.byType(MovementFormPage), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(trigger, findsOneWidget);
    },
  );
  testWidgets(
    'given compact bottom tabs when shown then the touch targets and colors stay available',
    (tester) async {
      var navTaps = 0;
      final navBar = HomeBottomNavigation(
        destinations: const [
          (
            label: 'Presupuesto',
            icon: Icons.account_balance_wallet_outlined,
            selectedBackground: Colors.blue,
            selectedIconColor: Colors.white,
          ),
          (
            label: 'Calendario',
            icon: Icons.calendar_month_outlined,
            selectedBackground: AppTheme.calendarSelectionBackground,
            selectedIconColor: AppTheme.calendarSelectionIcon,
          ),
          (
            label: 'Más',
            icon: Icons.more_horiz,
            selectedBackground: Colors.blue,
            selectedIconColor: Colors.white,
          ),
        ],
        selectedIndex: 1,
        onSelected: (_) => navTaps++,
      );
      await _open(
        tester,
        _HistoryRepository(),
        months: 0,
        bottomNavigation: navBar,
        width: 320,
        textScale: 1.6,
      );
      final navigation = find.byWidget(navBar);
      Finder pill(Color color) => find.byWidgetPredicate((widget) {
        return widget is Ink &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color == color;
      });
      final monthPill = pill(AppTheme.calendarMonthSelectionFill);
      final navPill = find.descendant(
        of: navigation,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AnimatedContainer &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).color ==
                  AppTheme.calendarSelectionBackground,
        ),
      );
      expect(tester.getSize(monthPill).height, 30);
      expect(tester.getSize(navPill).height, greaterThanOrEqualTo(56));
      expect(
        (tester.widget<Ink>(monthPill).decoration! as BoxDecoration)
            .borderRadius,
        AppTheme.calendarMonthPillRadius,
      );
      expect(
        (tester.widget<AnimatedContainer>(navPill).decoration! as BoxDecoration)
            .borderRadius,
        AppTheme.controlRadius,
      );
      final targets = find.descendant(
        of: navigation,
        matching: find.byType(InkWell),
      );
      expect(targets, findsNWidgets(3));
      for (var index = 0; index < 3; index++) {
        expect(
          tester.getSize(targets.at(index)).height,
          greaterThanOrEqualTo(56),
        );
      }

      expect(
        tester.getSize(find.byTooltip('Abrir menú de creación')),
        const Size.square(56),
      );
      expect(navTaps, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'refresh requires confirmation and replaces matching expense categories only once',
    (tester) async {
      final pending = Completer<int>();
      final categories = _CategoryRepository()..assignmentResult = pending;
      await _open(
        tester,
        _HistoryRepository(),
        months: 0,
        width: 320,
        textScale: 2,
        categoryRepository: categories,
        page: const CategoriesPage(),
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(CategoriesPage)),
      );
      final revision = container.read(movementRevisionProvider);
      final refresh = find.byTooltip('Actualizar categorías');
      final header = find.descendant(
        of: find.byType(CategoriesPage),
        matching: find.byType(DesignGradientHeader),
      );
      expect(find.descendant(of: header, matching: refresh), findsOneWidget);
      expect(
        find.descendant(of: refresh, matching: find.byIcon(Icons.refresh)),
        findsOneWidget,
      );
      expect(
        tester.getCenter(refresh).dx,
        greaterThan(tester.getCenter(header).dx),
      );
      expect(tester.getSize(refresh).shortestSide, greaterThanOrEqualTo(48));

      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(SwitchListTile), findsNothing);
      final title = find.text('¿Actualizar categorías?');
      final titleContext = tester.element(title);
      expect(DefaultTextStyle.of(titleContext).style.fontSize, 22);
      expect(MediaQuery.textScalerOf(titleContext).scale(22), 44);
      expect(find.text('Cancelar').hitTestable(), findsOneWidget);
      expect(find.text('Actualizar').hitTestable(), findsOneWidget);
      expect(
        find.textContaining('Revisaremos tus gastos de los últimos 120 días.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Algunos podrían cambiar de categoría.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(categories.assignmentCalls, 0);
      expect(container.read(movementRevisionProvider), revision);

      await tester.tap(refresh);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Actualizar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final busyButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton &&
              widget.tooltip == 'Actualizando categorías…',
        ),
      );
      expect(busyButton.onPressed, isNull);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('ALIMENTACIÓN'), findsOneWidget);
      expect(categories.overwriteOnAssignment, isTrue);
      expect(categories.assignmentCalls, 1);
      expect(container.read(movementRevisionProvider), revision);

      pending.complete(2);
      await tester.pumpAndSettle();
      expect(find.text('Gastos actualizados: 2'), findsOneWidget);
      expect(refresh, findsOneWidget);
      expect(container.read(movementRevisionProvider), revision + 1);
    },
  );

  testWidgets('failed refresh keeps the budget visible and permits a retry', (
    tester,
  ) async {
    final pending = Completer<int>();
    final categories = _CategoryRepository()..assignmentResult = pending;
    await _open(
      tester,
      _HistoryRepository(),
      months: 0,
      categoryRepository: categories,
      page: const CategoriesPage(),
    );
    final refresh = find.byTooltip('Actualizar categorías');
    await tester.tap(refresh);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Actualizar'));
    await tester.pump();
    pending.completeError(const NetworkFailure('Sin conexión'));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.text('ALIMENTACIÓN'), findsOneWidget);
    expect(categories.assignmentCalls, 1);

    categories.assignmentResult = null;
    await tester.tap(refresh);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();
    expect(categories.assignmentCalls, 2);
  });

  for (final (input, name) in [
    (' alimentación ', 'ALIMENTACIÓN'),
    ('  comidas  ', 'COMIDAS'),
  ]) {
    testWidgets(
      'category edit applies to existing expenses automatically with name $name',
      (tester) async {
        final categories = _CategoryRepository();
        await _open(
          tester,
          _HistoryRepository(),
          months: 0,
          categoryRepository: categories,
          page: const CategoriesPage(),
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(CategoriesPage)),
        );
        final revision = container.read(movementRevisionProvider);

        await tester.tap(find.text('ALIMENTACIÓN'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nombre'),
          input,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Presupuesto mensual'),
          '120',
        );
        await tester.pumpAndSettle();
        expect(find.text('Actualizar gastos existentes'), findsNothing);
        await tester.tap(find.byTooltip('Guardar'));
        await tester.pumpAndSettle();

        expect(find.text(name), findsOneWidget);
        expect(categories.saved?.first.name, name);
        expect(categories.updatedCategoryId, _foodCategoryId);
        expect(categories.saved?.first.id, _foodCategoryId);
        expect(categories.updatedExpenseHistory, isTrue);
        expect(container.read(movementRevisionProvider), revision + 1);
      },
    );
  }

  testWidgets('annual group preselects its cadence when creating a category', (
    tester,
  ) async {
    final categories = _CategoryRepository();
    await _open(
      tester,
      _HistoryRepository(),
      months: 0,
      categoryRepository: categories,
      page: const CategoriesPage(),
    );
    await tester.tap(find.text('Anual'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes categorías anuales'), findsOneWidget);
    await tester.tap(find.byTooltip('Abrir menú de creación'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Categoría'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Viajes',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Presupuesto anual'),
      '1200',
    );
    await tester.tap(find.byTooltip('Guardar'));
    await tester.pumpAndSettle();
    expect(categories.saved?.last.budgetPeriod, CategoryBudgetPeriod.annual);
    expect(categories.saved?.last.limit.amount, 120000);
    expect(find.text('VIAJES'), findsOneWidget);
    expect(find.text('ALIMENTACIÓN'), findsNothing);
  });

  testWidgets(
    'changing cadence requires a new amount and confirmation and opens the destination group',
    (tester) async {
      final categories = _CategoryRepository();
      await _open(
        tester,
        _HistoryRepository(),
        months: 0,
        categoryRepository: categories,
        page: const CategoriesPage(),
      );
      await tester.tap(find.text('ALIMENTACIÓN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anual'));
      await tester.pumpAndSettle();
      final annualLimit = find.widgetWithText(
        TextFormField,
        'Presupuesto anual',
      );
      expect(
        tester.widget<TextFormField>(annualLimit).controller?.text,
        isEmpty,
      );

      await tester.enterText(annualLimit, '1200');
      await tester.tap(find.byTooltip('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Cambiar período del presupuesto'), findsOneWidget);
      expect(find.text('Nuevo límite: PEN 1.200,00'), findsOneWidget);
      expect(find.textContaining('el período anual'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(categories.saved, isNull);
      expect(
        tester.widget<TextFormField>(annualLimit).controller?.text,
        '1200',
      );

      await tester.tap(find.byTooltip('Guardar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      expect(categories.saved?.first.id, _foodCategoryId);
      expect(categories.saved?.first.budgetPeriod, CategoryBudgetPeriod.annual);
      expect(find.text('ALIMENTACIÓN'), findsOneWidget);
      expect(find.textContaining('Enero a diciembre'), findsNothing);
    },
  );

  testWidgets(
    'given Budget when creating a category then a positive amount rule is saved',
    (tester) async {
      final categories = _CategoryRepository();
      await _open(
        tester,
        _HistoryRepository(),
        months: 0,
        reduceMotion: true,
        categoryRepository: categories,
        page: const CategoriesPage(),
      );
      await tester.tap(find.byTooltip('Abrir menú de creación'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo gasto'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Categoría'));
      await tester.pumpAndSettle();
      expect(find.text('Gasto'), findsNothing);
      expect(find.text('Ingreso'), findsNothing);
      expect(find.text('Comparar monto'), findsNothing);

      Finder field(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == label,
      );
      await tester.enterText(field('Nombre'), 'Educación');
      await tester.enterText(field('Presupuesto mensual'), '100');
      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();
      final amountGroup = find.byKey(const ValueKey('Monto'));
      await tester.ensureVisible(amountGroup);
      await tester.tap(amountGroup);
      await tester.pumpAndSettle();
      final amountOperator = find.byKey(const ValueKey('amount operator'));
      await tester.ensureVisible(amountOperator);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: amountOperator, matching: find.text('Mayor que')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(field('Monto'));
      await tester.enterText(field('Monto'), '0');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final save = find.byTooltip('Guardar');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(categories.saved, isNull);
      expect(find.text('Ingresa un monto mayor a cero.'), findsOneWidget);

      await tester.ensureVisible(field('Monto'));
      await tester.enterText(field('Monto'), '6');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Guardar cambios'), findsNothing);
      final saved = categories.saved!;
      expect(saved.map((value) => value.name), [
        'ALIMENTACIÓN',
        'TRANSPORTE',
        'EDUCACIÓN',
      ]);
      final condition = saved.last.matching!.amount!;
      expect(condition.operator, AmountMatchOperator.greaterThan);
      expect(condition.value, 600);
      expect(find.byTooltip('Abrir menú de creación'), findsOneWidget);

      final existing = find.text('EDUCACIÓN');
      await tester.ensureVisible(existing);
      await tester.tap(existing);
      await tester.pumpAndSettle();
      await tester.enterText(field('Nombre'), 'Estudios');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(categories.saved!.last.name, 'ESTUDIOS');

      final updated = find.text('ESTUDIOS');
      await tester.ensureVisible(updated);
      await tester.tap(updated);
      await tester.pumpAndSettle();
      final delete = find.byTooltip('Eliminar categoría');
      final toolbar = find.byType(AppBar);
      expect(find.descendant(of: toolbar, matching: delete), findsOneWidget);
      expect(
        find.descendant(
          of: delete,
          matching: find.byIcon(Icons.delete_outline),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(delete);
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(categories.saved!.last.name, 'ESTUDIOS');
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();
      expect(categories.saved!.map((value) => value.name), [
        'ALIMENTACIÓN',
        'TRANSPORTE',
      ]);
    },
  );

  testWidgets(
    'given a narrow calendar and large text when shown then the right summary fits and rows use even spacing',
    (tester) async {
      tester.view.padding = const FakeViewPadding(top: 28);
      addTearDown(tester.view.resetPadding);
      await _open(
        tester,
        _HistoryRepository(currentAmount: '1234567890.00', showSecondRow: true),
        months: 0,
        width: 320,
        textScale: 1.6,
      );

      final strip = tester.getRect(find.byType(PageView));
      expect(strip.top, 76);
      expect(strip.height, 48);
      final roundedHeader = find.ancestor(
        of: find.byType(PageView),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ClipRRect &&
              widget.borderRadius == AppTheme.calendarHeaderBorderRadius,
        ),
      );
      final headerBounds = tester.getRect(roundedHeader);
      final bodyBounds = tester.getRect(find.byType(CustomScrollView));
      expect(
        headerBounds.bottom - bodyBounds.top,
        AppTheme.calendarHeaderBottomRadius,
      );
      expect(
        tester.getTopLeft(find.text('Enero 2026')).dy,
        greaterThan(headerBounds.bottom),
      );
      expect(tester.getCenter(find.text('ENE')).dx, strip.center.dx);

      final summary = tester.getRect(
        find
            .ancestor(of: find.text('Gastos'), matching: find.byType(InkWell))
            .first,
      );
      expect(summary.left, 164);
      expect(summary.right, 312);
      const amount = '- S/1.234.567.890,20';
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(amount))),
        findsWidgets,
      );
      expect(
        summary.contains(tester.getRect(find.text(amount)).center),
        isTrue,
      );
      expect(find.byIcon(Icons.chevron_right), findsNothing);

      final rows = find.byType(MovementTile);
      expect(rows, findsNWidgets(2));
      final first = tester.getRect(rows.first);
      final second = tester.getRect(rows.last);
      expect(first.left, 8);
      expect(first.right, 312);
      expect(second.top - first.bottom, first.left);
      expect(tester.takeException(), isNull);
    },
  );
}

Loan _loan(
  String counterparty,
  LoanSide side, {
  CurrencyCode currency = CurrencyCode.pen,
  bool isPaid = false,
  DateTime? date,
}) => Loan(
  id: counterparty,
  side: side,
  counterparty: counterparty,
  currency: currency,
  principal: 10000,
  interest: 0,
  dueDate: DateTime.utc(2025, 12),
  date: date ?? DateTime.utc(2025, 11),
  paid: isPaid ? 10000 : 0,
  remaining: isPaid ? 0 : 10000,
  isPaid: isPaid,
  overdue: !isPaid,
  payments: const [],
);

Future<void> _open(
  WidgetTester tester,
  _HistoryRepository repository, {
  required int months,
  Locale locale = const Locale('es'),
  double width = 390,
  double textScale = 1,
  bool reduceMotion = false,
  Widget? bottomNavigation,
  Widget page = const CalendarPage(),
  CategoryRepository? categoryRepository,
  Future<List<Loan>> Function()? loadLoans,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 640);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => bottomNavigation == null
            ? page
            : Scaffold(bottomNavigationBar: bottomNavigation, body: page),
      ),
      GoRoute(
        path: AppRoutes.newExpense,
        builder: (_, _) => const MovementFormPage(),
      ),
      GoRoute(
        path: AppRoutes.analysis,
        builder: (_, state) =>
            AnalysisPage(initialMonth: state.extra! as DateTime),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        expenseAssignmentLookbackDaysProvider.overrideWith((_) async => 120),
        appConfigProvider.overrideWithValue(
          AppConfig(
            apiBaseUrl: '',
            callerName: '',
            googleClientId: null,
            googleWebClientId: null,
            expenseHistoryMonths: months,
          ),
        ),
        calendarClockProvider.overrideWithValue(
          () => DateTime.utc(2026, 1, 12, 15),
        ),
        expenseAnalysisReaderProvider.overrideWithValue(repository),
        expenseWriterProvider.overrideWithValue(repository),
        movementReaderProvider.overrideWithValue(repository),
        gmailMovementImporterProvider.overrideWithValue(repository),
        categoryRepositoryProvider.overrideWithValue(
          categoryRepository ?? _CategoryRepository(),
        ),
        currenciesProvider.overrideWith((ref) => [CurrencyCode.pen]),
        loansProvider.overrideWith((_) async => await loadLoans?.call() ?? []),
      ],
      child: MaterialApp.router(
        theme: AppTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        ),
        locale: locale,
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _HistoryRepository
    implements
        ExpenseAnalysisReader,
        ExpenseWriter,
        MovementReader,
        GmailMovementImporter {
  _HistoryRepository({
    this.empty = false,
    this.totalsUnavailable = false,
    this.currentAmount = '0.10',
    this.showSecondRow = false,
    this.updateGate,
    this.unknownCurrency = false,
    this.undated = false,
    this.includeIncome = false,
    this.expenseDateOffset = const Duration(days: 2),
  });

  final bool empty;
  final bool totalsUnavailable;
  final String currentAmount;
  final bool showSecondRow;
  final searches = <ExpenseSearchCriteria>[];
  final Completer<void>? updateGate;
  final bool unknownCurrency;
  final bool undated;
  final bool includeIncome;
  final Duration expenseDateOffset;
  ExpenseWriteRequest? updated;
  String? deletedId;

  @override
  Future<MovementPage<Movement>> searchMovements({
    required DateTime from,
    required DateTime to,
    required bool includeUndated,
    String? encodedCursor,
  }) async {
    final page = await _search(
      criteria: ExpenseSearchCriteria(
        from: from,
        to: to,
        includeUndated: includeUndated,
      ),
      encodedCursor: encodedCursor,
    );
    if (!includeIncome) return page;
    return MovementPage(
      items: [
        ...page.items,
        Income(
          id: 'salary',
          date: from.add(expenseDateOffset),
          type: 'SALARY',
          frequency: IncomeFrequency.monthly,
          money: const Money(amount: 100000, currency: CurrencyCode.pen),
          source: 'MANUAL',
          comments: 'Salario recibido',
        ),
      ],
      nextCursor: page.nextCursor,
      omittedCount: page.omittedCount,
    );
  }

  Future<MovementPage<Expense>> _search({
    required ExpenseSearchCriteria criteria,
    String? encodedCursor,
  }) async {
    searches.add(criteria);
    if (empty || deletedId != null) {
      return const MovementPage(items: []);
    }
    final month = criteria.from ?? DateTime.utc(2026, 1, 1);
    if (month.month == 12 && encodedCursor == null) {
      return const MovementPage(items: [], nextCursor: 'second');
    }
    return MovementPage(
      items: [
        Expense(
          id: '${month.month}',
          date: undated ? null : month.add(expenseDateOffset),
          money: unknownCurrency
              ? Money(amount: 0, currency: CurrencyCode.fromCode('UNKNOWN'))
              : const Money(amount: 20, currency: CurrencyCode.pen),
          source: undated ? 'BCP_EXPENSES_DEBIT_CARD' : 'MANUAL',
          gmailMessageId: undated ? 'gmail-id' : null,
          recipient: undated ? 'Comercio' : null,
          category: undated ? 'ALIMENTACION' : null,
          comments: undated ? 'Recibo' : 'Expense ${month.month}',
        ),
        if (showSecondRow)
          Expense(
            id: 'second-${month.month}',
            date: month.add(const Duration(days: 2)),
            money: const Money(amount: 40, currency: CurrencyCode.pen),
            source: 'MANUAL',
            comments: 'Second expense',
          ),
      ],
    );
  }

  @override
  Future<MovementSummary> summarize({
    required DateTime from,
    required DateTime to,
    required String targetCurrency,
  }) async {
    if (totalsUnavailable) throw const NetworkFailure('Total no disponible');
    final monthly = from.month == 1
        ? (currentAmount == '0.10' ? '0.30' : '1234567890.20')
        : '3.00';
    return MovementSummary(
      netDays: const [],
      expenses: MovementDirectionSummary(
        totalAmount: monthly,
        days: [
          DailyMovementTotal(
            date: DateTime(from.year, from.month, 3),
            totalAmount: from.month == 1 ? currentAmount : '1.00',
            currency: 'PEN',
          ),
          DailyMovementTotal(
            date: DateTime(from.year, from.month, 4),
            totalAmount: from.month == 1 ? '0.20' : '2.00',
            currency: 'PEN',
          ),
        ],
      ),
      incomes: MovementDirectionSummary(
        totalAmount: includeIncome ? '1000.00' : '0.00',
        days: [
          if (includeIncome)
            DailyMovementTotal(
              date: DateTime(from.year, from.month, 3),
              totalAmount: '1000.00',
              currency: 'PEN',
            ),
        ],
      ),
    );
  }

  @override
  Future<List<ExpenseAnalysisCurrency>> read({
    required DateTime from,
    required DateTime to,
  }) async => const [
    ExpenseAnalysisCurrency(
      currency: 'PEN',
      totalAmount: '8.50',
      categories: [
        ExpenseAnalysisCategory(
          name: 'Mercado',
          amount: '4.25',
          ratio: .4,
          percentage: 40,
        ),
      ],
    ),
  ];

  @override
  Future<String> create(ExpenseWriteRequest request) =>
      throw UnimplementedError();

  @override
  Future<void> delete(String expenseId) async {
    deletedId = expenseId;
  }

  @override
  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  }) async {
    updated = request;
    await updateGate?.future;
  }

  @override
  Future<List<String>> sync(String gmailAccessToken) =>
      throw UnimplementedError();
}

const _foodCategoryId = '507f1f77bcf86cd799439000';

class _CategoryRepository implements CategoryRepository {
  _CategoryRepository({this.failFirstLoad = false});

  final bool failFirstLoad;
  int loads = 0;
  List<ExpenseCategory>? saved;
  String? updatedCategoryId;
  bool? updatedExpenseHistory;
  bool? overwriteOnAssignment;
  Completer<int>? assignmentResult;
  int assignmentCalls = 0;

  @override
  Future<CategoryBudgetSnapshot> loadBudget() async {
    loads++;
    if (failFirstLoad && loads == 1) throw const NetworkFailure('Sin conexión');
    return budgetFixture(_list());
  }

  List<ExpenseCategory> _list() =>
      saved ??
      [
        for (final name in ['ALIMENTACIÓN', 'TRANSPORTE'])
          ExpenseCategory(
            id: name == 'ALIMENTACIÓN'
                ? _foodCategoryId
                : '507f1f77bcf86cd799439001',
            currency: CurrencyCode.pen,
            name: name,
            limit: const CategoryLimit(
              amount: 10000,
              isExceeded: false,
              balance: 10000,
            ),
            recipientPatterns: const [],
          ),
      ];

  @override
  Future<ExpenseCategory> create(CategoryDraft draft) async {
    final created = categoryFixture('507f1f77bcf86cd799439002', draft);
    saved = [..._list(), created];
    return created;
  }

  @override
  Future<ExpenseCategory> update(
    String categoryId,
    CategoryDraft draft, {
    required bool updateExistingExpenses,
  }) async {
    final settings = _list();
    final category = categoryFixture(categoryId, draft);
    updatedCategoryId = categoryId;
    updatedExpenseHistory = updateExistingExpenses;
    saved = [
      for (final item in settings)
        if (item.id == categoryId) category else item,
    ];
    return category;
  }

  @override
  Future<void> delete(String categoryId) async {
    final settings = _list();
    saved = [
      for (final item in settings)
        if (item.id != categoryId) item,
    ];
  }

  @override
  Future<int> assignExisting({
    required bool overwriteExistingCategories,
  }) async {
    overwriteOnAssignment = overwriteExistingCategories;
    assignmentCalls++;
    if (assignmentResult case final pending?) return pending.future;
    return 2;
  }
}
