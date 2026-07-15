import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/router/app_router.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_bottom_navigation.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/daily_expense_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/analysis_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/calendar_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/expense_detail_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/expense_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/calendar_expense_icon.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/expense_tile.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

void main() {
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
            tester.getBottomLeft(find.byType(ExpenseTile).last).dy,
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
      expect(repository.searches.last.to, DateTime.utc(2026, 1, 1, 4, 59, 59));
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
      expect(find.text('Sin gastos este mes'), findsOneWidget);
      final unavailableTotal = find.text('Total no disponible');
      expect(unavailableTotal, findsOneWidget);
      expect(
        tester.widget<Text>(unavailableTotal).style?.color,
        AppTheme.calendarArtText,
      );
      expect(tester.takeException(), isNull);
    },
  );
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
    'given an expense when tapped then its tile expands into detail and returns',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0);
      final tile = find.byType(ExpenseTile);
      final detail = find.byType(ExpenseDetailPage);
      final tileHeight = tester.getSize(tile).height;
      expect(
        find.ancestor(of: tile, matching: find.byType(OpenContainer<void>)),
        findsOneWidget,
      );

      await tester.tap(tile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final animatedHeight = tester.getRect(detail).height;
      expect(animatedHeight, greaterThan(tileHeight));
      expect(animatedHeight, lessThan(640));
      await tester.pumpAndSettle();
      expect(find.text('Detalle del gasto'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.getRect(detail).height, lessThan(640));
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(tile, findsOneWidget);
    },
  );

  testWidgets(
    'given reduced motion when tapping an expense then detail opens without expansion',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0, reduceMotion: true);
      expect(find.byType(OpenContainer<void>), findsNothing);
      await tester.tap(find.byType(ExpenseTile));
      await tester.pumpAndSettle();
      expect(find.text('Detalle del gasto'), findsOneWidget);
    },
  );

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
    'given the calendar when opening the create menu then it animates and dismisses without activating the background',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0);
      final trigger = find.byTooltip('Abrir menú de creación');
      final close = find.byTooltip('Cerrar menú de creación');
      final expenseAction = find.widgetWithText(FilledButton, 'Gastos');
      final originalCenter = tester.getCenter(trigger);
      final backgroundSummaryCenter = tester.getCenter(find.text('Gastos'));

      await tester.tap(trigger);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      final rotation = find.ancestor(
        of: close,
        matching: find.byType(RotationTransition),
      );
      double turns() => tester.widget<RotationTransition>(rotation).turns.value;
      double glyphOpacity(IconData icon) {
        final glyph = find.descendant(of: close, matching: find.byIcon(icon));
        final fades = find.ancestor(
          of: glyph,
          matching: find.byType(FadeTransition),
        );
        return tester
            .widget<FadeTransition>(find.descendant(of: close, matching: fades))
            .opacity
            .value;
      }

      expect(
        find.descendant(
          of: rotation,
          matching: find.byType(FloatingActionButton),
        ),
        findsOneWidget,
      );
      final middleOfSpin = turns();
      expect(middleOfSpin, inExclusiveRange(.3, 1.0));
      expect(glyphOpacity(Icons.add), 1);
      expect(glyphOpacity(Icons.close), 0);

      await tester.pump(const Duration(milliseconds: 140));
      expect(turns(), 1);
      expect(glyphOpacity(Icons.close), inExclusiveRange(0.0, 1.0));
      await tester.pumpAndSettle();
      expect(glyphOpacity(Icons.add), 0);
      expect(glyphOpacity(Icons.close), 1);
      expect(tester.getCenter(close), originalCenter);
      expect(expenseAction, findsOneWidget);
      expect(find.text('Ingresos'), findsNothing);

      await tester.tapAt(backgroundSummaryCenter);
      await tester.pumpAndSettle();
      expect(expenseAction, findsNothing);
      expect(find.byType(AnalysisPage), findsNothing);

      await tester.tap(trigger);
      await tester.pumpAndSettle();
      await tester.tap(close);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(turns(), 1);
      expect(glyphOpacity(Icons.close), inExclusiveRange(0.0, 1.0));

      await tester.pump(const Duration(milliseconds: 140));
      expect(turns(), closeTo(middleOfSpin, .04));
      expect(glyphOpacity(Icons.add), 1);
      expect(glyphOpacity(Icons.close), 0);
      await tester.pumpAndSettle();
      expect(expenseAction, findsNothing);

      await tester.tap(trigger);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(expenseAction, findsNothing);
      expect(trigger, findsOneWidget);

      await tester.tap(trigger);
      await tester.pumpAndSettle();
      await tester.tap(expenseAction);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ExpenseFormPage), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormPage), findsOneWidget);
      expect(close, findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(trigger, findsOneWidget);
    },
  );

  testWidgets(
    'given compact bottom tabs when opening creation then the touch targets and colors stay available',
    (tester) async {
      var navTaps = 0;
      final navBar = HomeBottomNavigation(
        destinations: const [
          (
            label: 'Meta',
            icon: Icons.flag_outlined,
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
      final navPill = pill(AppTheme.calendarSelectionBackground);
      expect(tester.getSize(monthPill).height, 30);
      expect(tester.getSize(navPill).height, tester.getSize(monthPill).height);
      expect(
        (tester.widget<Ink>(monthPill).decoration! as BoxDecoration)
            .borderRadius,
        AppTheme.calendarMonthPillRadius,
      );
      expect(
        (tester.widget<Ink>(navPill).decoration! as BoxDecoration).borderRadius,
        AppTheme.controlRadius,
      );
      final targets = find.descendant(
        of: navigation,
        matching: find.byType(InkWell),
      );
      expect(targets, findsNWidgets(3));
      for (var index = 0; index < 3; index++) {
        expect(tester.getSize(targets.at(index)).height, 48);
      }

      await tester.tap(find.byTooltip('Abrir menú de creación'));
      await tester.pumpAndSettle();
      final scrim = find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox &&
            widget.color == AppTheme.calendarCreateMenuScrim,
      );
      expect(tester.getRect(scrim).bottom, tester.getRect(navigation).top);
      expect(tester.getRect(scrim).top, lessThanOrEqualTo(0));
      final action = find.widgetWithText(FilledButton, 'Gastos');
      final actionPill = find.descendant(
        of: action,
        matching: find.byType(Ink),
      );
      expect(tester.getSize(action).height, 48);
      expect(tester.getSize(actionPill).height, 48);
      final surface =
          tester.widget<Ink>(actionPill).decoration! as ShapeDecoration;
      expect(surface.shape, const StadiumBorder());
      expect(
        tester
            .widget<FilledButton>(action)
            .style
            ?.shape
            ?.resolve(const <WidgetState>{}),
        surface.shape,
      );
      final actionLabel = find.descendant(
        of: action,
        matching: find.text('Gastos'),
      );
      expect(
        tester.widget<Text>(actionLabel).style?.fontWeight,
        FontWeight.w400,
      );
      final actionIcon = find.descendant(
        of: action,
        matching: find.byType(CalendarExpenseIcon),
      );
      final iconFrame = tester.widget<DecoratedBox>(
        find.descendant(of: actionIcon, matching: find.byType(DecoratedBox)),
      );
      expect((iconFrame.decoration as BoxDecoration).shape, BoxShape.circle);
      expect(find.byType(CalendarExpenseIcon), findsNWidgets(2));

      await tester.tapAt(tester.getCenter(find.byTooltip('Más')));
      await tester.pumpAndSettle();
      expect(navTaps, 0);
      expect(scrim, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'given reduced motion when choosing Gastos then the menu closes and only the existing form opens',
    (tester) async {
      await _open(tester, _HistoryRepository(), months: 0, reduceMotion: true);
      final trigger = find.byTooltip('Abrir menú de creación');
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      final route = ModalRoute.of(
        tester.element(find.widgetWithText(FilledButton, 'Gastos')),
      );
      expect((route as RawDialogRoute).transitionDuration, Duration.zero);
      await tester.tap(find.widgetWithText(FilledButton, 'Gastos'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormPage), findsOneWidget);
      expect(find.byTooltip('Cerrar menú de creación'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormPage), findsNothing);
      expect(trigger, findsOneWidget);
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

      final rows = find.byType(ExpenseTile);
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

Future<void> _open(
  WidgetTester tester,
  _HistoryRepository repository, {
  required int months,
  Locale locale = const Locale('es'),
  double width = 390,
  double textScale = 1,
  bool reduceMotion = false,
  Widget? bottomNavigation,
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
            ? const CalendarPage()
            : Scaffold(
                bottomNavigationBar: bottomNavigation,
                body: const CalendarPage(),
              ),
      ),
      GoRoute(
        path: AppRoutes.newExpense,
        builder: (_, _) => const ExpenseFormPage(),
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
        expenseRepositoryProvider.overrideWithValue(repository),
        currenciesProvider.overrideWith((ref) => [CurrencyCode.pen]),
      ],
      child: MaterialApp.router(
        theme: AppTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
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

class _HistoryRepository implements ExpenseRepository {
  _HistoryRepository({
    this.empty = false,
    this.totalsUnavailable = false,
    this.currentAmount = '0.10',
    this.showSecondRow = false,
  });

  final bool empty;
  final bool totalsUnavailable;
  final String currentAmount;
  final bool showSecondRow;
  final searches = <ExpenseSearchCriteria>[];

  @override
  Future<ExpensePageResult> search({
    required ExpenseSearchCriteria criteria,
    String? encodedCursor,
  }) async {
    searches.add(criteria);
    if (empty) return const ExpensePageResult(expenses: []);
    final month = criteria.from!;
    if (month.month == 12 && encodedCursor == null) {
      return const ExpensePageResult(expenses: [], nextCursor: 'second');
    }
    return ExpensePageResult(
      expenses: [
        Expense(
          id: '${month.month}',
          date: month.add(const Duration(days: 2)),
          money: const Money(amount: 20, currency: CurrencyCode.pen),
          source: 'MANUAL',
          recipient: 'Expense ${month.month}',
        ),
        if (showSecondRow)
          Expense(
            id: 'second-${month.month}',
            date: month.add(const Duration(days: 2)),
            money: const Money(amount: 40, currency: CurrencyCode.pen),
            source: 'MANUAL',
            recipient: 'Second expense',
          ),
      ],
    );
  }

  @override
  Future<List<DailyExpenseTotal>> dailyTotals({
    required DateTime from,
    required DateTime to,
    String? targetCurrency,
  }) async {
    if (totalsUnavailable) throw const NetworkFailure('Total no disponible');
    return [
      DailyExpenseTotal(
        date: DateTime(from.year, from.month, 3),
        totalAmount: from.month == 1 ? currentAmount : '1.00',
        currency: 'PEN',
      ),
      DailyExpenseTotal(
        date: DateTime(from.year, from.month, 4),
        totalAmount: from.month == 1 ? '0.20' : '2.00',
        currency: 'PEN',
      ),
    ];
  }

  @override
  Future<String> create(ExpenseWriteRequest request) =>
      throw UnimplementedError();

  @override
  Future<void> delete(String expenseId) => throw UnimplementedError();

  @override
  Future<void> update({
    required String expenseId,
    required ExpenseWriteRequest request,
  }) => throw UnimplementedError();

  @override
  Future<List<String>> sync(String gmailAccessToken) =>
      throw UnimplementedError();
}
