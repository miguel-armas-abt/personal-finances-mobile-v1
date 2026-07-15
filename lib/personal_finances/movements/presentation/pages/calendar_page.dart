import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_state.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/controllers/bank_sync_preferences_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/app/router/app_router.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_create_menu.dart';

import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/daily_movement_total.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/movement_amount_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/analysis_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/editable_movement_tile.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/calendar_movement_icon.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/movement_card_transition.dart';

import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({this.createMenuBackdrop, this.headerLeading, super.key});

  final LayerLink? createMenuBackdrop;
  final Widget? headerLeading;

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late final List<DateTime> _months;
  late final List<GlobalKey> _monthHeaders;
  late final PageController _monthStrip;
  final _scroll = ScrollController();
  final _loaded = {0};
  int _selected = 0;
  bool _readingScroll = false;
  bool _jumping = false;
  bool _syncing = false;

  DateTime get _month => _months[_selected];

  @override
  void initState() {
    super.initState();
    final today = ref
        .read(expenseTimeZoneProvider)
        .wallTime(ref.read(calendarClockProvider)());
    final history = ref.read(appConfigProvider).expenseHistoryMonths;
    _months = List.generate(
      history + 1,
      (index) => DateTime(today.year, today.month - index),
      growable: false,
    );
    _monthHeaders = List.generate(_months.length, (_) => GlobalKey());
    _monthStrip = PageController(initialPage: history, viewportFraction: .2);
    _scroll.addListener(_scheduleSelectionFromScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _monthStrip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(preferencesProvider).currency;
    final currencySpec = ref
        .watch(currenciesProvider)
        .asData
        ?.value
        .where((item) => item.code == currency)
        .firstOrNull;
    final symbol = currencySpec?.symbol ?? currency;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final month = ref.watch(calendarMonthProvider(_month));
    final snapshot = month.value;
    final incomeData = snapshot?.incomeTotals;
    final expenseData = snapshot?.expenseTotals;
    final incomeLabel = incomeData == null || incomeData.byDay.isEmpty
        ? null
        : formatIncomeInflow(incomeData.totalAmount, symbol, locale);
    final totalLabel =
        month.hasError || (snapshot != null && expenseData == null)
        ? context.tr('Total no disponible')
        : expenseData == null
        ? '…'
        : formatExpenseOutflow(expenseData.totalAmount, symbol, locale);

    return Scaffold(
      floatingActionButton: DesignCreateMenu(
        backdrop: widget.createMenuBackdrop,
        actions: [
          DesignCreateAction(
            label: context.tr('Gastos'),
            icon: const CalendarMovementIcon(),
            onSelected: () => context.push<void>(AppRoutes.newExpense),
          ),
          DesignCreateAction(
            label: context.tr('Ingreso'),
            icon: const CalendarMovementIcon(income: true),
            onSelected: () => context.push<void>(AppRoutes.newIncome),
          ),
        ],
      ),
      body: CustomMultiChildLayout(
        delegate: _CalendarLayout(),
        children: [
          LayoutId(
            id: _CalendarSlot.content,
            child: Semantics(
              sortKey: const OrdinalSortKey(1),
              child: RefreshIndicator(
                edgeOffset: AppTheme.calendarHeaderBottomRadius,
                onRefresh: () async {
                  try {
                    final provider = calendarMonthProvider(_month);
                    ref.invalidate(provider);
                    await ref.read(provider.future);
                  } on AppFailure {
                    // The month renders the refresh error.
                  }
                },
                child: CustomScrollView(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    for (final (index, month) in _months.indexed) ...[
                      SliverToBoxAdapter(
                        child: RepaintBoundary(
                          key: _monthHeaders[index],
                          child: _MonthArt(
                            month: month,
                            overlapsHeader: index == 0,
                          ),
                        ),
                      ),
                      _MonthExpenses(
                        month: month,
                        hasFollowingMonth: index < _months.length - 1,
                        load: _loaded.contains(index),

                        currencySymbol: symbol,
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 80)),
                  ],
                ),
              ),
            ),
          ),
          LayoutId(
            id: _CalendarSlot.header,
            child: Semantics(
              sortKey: const OrdinalSortKey(0),
              child: _CalendarHeader(
                leading: widget.headerLeading,
                monthStrip: _monthStrip,
                months: _months,
                selected: _selected,
                total: totalLabel,
                income: incomeLabel,
                hasTotal: expenseData != null && !month.hasError,
                onMonthChanged: _selectFromStrip,
                syncing: _syncing,
                onSync: _syncGmail,
                onFilter: () => context.push<void>(
                  AppRoutes.movementFilters,
                  extra: MovementFilterPreset(month: _month),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _syncGmail() async {
    if (_syncing) return;
    final user = ref.read(authControllerProvider).session?.user.id;
    bool isActive() {
      if (!mounted) return false;
      final auth = ref.read(authControllerProvider);
      return auth.status == AuthStatus.authenticated &&
          auth.session?.user.id == user;
    }

    if (!isActive()) return;
    setState(() => _syncing = true);
    try {
      final preferences = await ref
          .read(bankSyncPreferencesRepositoryProvider)
          .load();
      if (!isActive()) return;
      if (preferences.selectedCodes.isEmpty) {
        _showSyncMessage('Selecciona y guarda tus bancos en Configuración.');
        return;
      }

      final ids = await ref
          .read(movementSyncServiceProvider)
          .syncFromGmail(
            isActive: isActive,
            onImportFinished: () =>
                ref.read(movementRevisionProvider.notifier).increment(),
          );
      if (!isActive()) return;
      if (ids.isEmpty) {
        _showSyncMessage('No se encontraron movimientos nuevos.');
      } else {
        _showSyncMessage('Se sincronizaron {count} movimientos.', {
          'count': ids.length,
        });
      }
    } on AppFailure catch (failure) {
      if (isActive()) _showSyncMessage(failure.message);
    } on Exception {
      if (isActive()) _showSyncMessage('No se pudo sincronizar con Gmail.');
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _showSyncMessage(
    String message, [
    Map<String, Object> values = const {},
  ]) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr(message, values))));
  }

  void _selectFromStrip(int index) {
    if (_selected == index) return;
    _jumping = true;
    _activate(index);
    if (_monthStrip.hasClients) {
      final page = _months.length - 1 - index;
      if (_monthStrip.page?.round() != page) _monthStrip.jumpToPage(page);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selected != index) return;
      final offset = _offset(index);
      if (offset != null && _scroll.hasClients) {
        _scroll.jumpTo(
          offset.clamp(0, _scroll.position.maxScrollExtent).toDouble(),
        );
      }
      _jumping = false;
    });
  }

  void _scheduleSelectionFromScroll() {
    if (_readingScroll || _jumping) return;
    _readingScroll = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readingScroll = false;
      if (!mounted || _jumping || !_scroll.hasClients) return;
      final position = _scroll.position;
      var visible = 0;
      for (var index = 1; index < _months.length; index++) {
        final offset = _offset(index);
        if (offset == null || offset > position.pixels + 28) break;
        visible = index;
      }
      if (position.maxScrollExtent > 0 && position.extentAfter < 1) {
        visible = _months.length - 1;
      }
      if (visible == _selected) return;
      _activate(visible);
      if (_monthStrip.hasClients) {
        _monthStrip.jumpToPage(_months.length - 1 - visible);
      }
    });
  }

  void _activate(int index) => setState(() {
    _selected = index;
    _loaded.add(index);
  });

  double? _offset(int index) {
    final object = _monthHeaders[index].currentContext?.findRenderObject();
    if (object is! RenderBox || !object.attached || !object.hasSize) {
      return null;
    }
    return RenderAbstractViewport.of(
          object,
        ).getOffsetToReveal(object, 0).offset -
        AppTheme.calendarHeaderBottomRadius;
  }
}

enum _CalendarSlot { content, header }

class _CalendarLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final header = layoutChild(
      _CalendarSlot.header,
      BoxConstraints(
        maxHeight: size.height,
        minWidth: size.width,
        maxWidth: size.width,
      ),
    );
    final contentTop = (header.height - AppTheme.calendarHeaderBottomRadius)
        .clamp(0.0, size.height)
        .toDouble();
    layoutChild(
      _CalendarSlot.content,
      BoxConstraints.tightFor(
        width: size.width,
        height: size.height - contentTop,
      ),
    );
    positionChild(_CalendarSlot.header, Offset.zero);
    positionChild(_CalendarSlot.content, Offset(0, contentTop));
  }

  @override
  bool shouldRelayout(_CalendarLayout oldDelegate) => false;
}

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.leading,
    required this.monthStrip,
    required this.months,
    required this.selected,
    required this.total,
    required this.income,
    required this.hasTotal,
    required this.onMonthChanged,
    required this.onFilter,
    required this.onSync,
    required this.syncing,
  });

  final Widget? leading;
  final PageController monthStrip;
  final List<DateTime> months;
  final int selected;
  final String total;
  final String? income;
  final bool hasTotal;
  final ValueChanged<int> onMonthChanged;
  final VoidCallback onFilter;
  final VoidCallback onSync;
  final bool syncing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final monthNames = DateFormat.MMMM(locale);
    final fullMonth = DateFormat.yMMMM(locale);
    return DesignGradientHeader(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
              child: Row(
                children: [
                  ?leading,
                  const Spacer(),
                  IconButton(
                    tooltip: context.tr(
                      syncing
                          ? 'Sincronizando Gmail…'
                          : 'Sincronizar con Gmail',
                    ),
                    color: Colors.white,
                    onPressed: syncing ? null : onSync,
                    icon: syncing
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded),
                  ),
                  IconButton(
                    tooltip: context.tr('Filtrar movimientos'),
                    color: Colors.white,
                    onPressed: onFilter,
                    icon: const Icon(Icons.filter_list_rounded),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: PageView.builder(
              controller: monthStrip,
              itemCount: months.length,
              onPageChanged: (page) => onMonthChanged(months.length - 1 - page),
              itemBuilder: (context, page) {
                final index = months.length - 1 - page;
                final month = months[index];
                final isSelected = index == selected;
                final label = String.fromCharCodes(
                  monthNames.format(month).runes.take(3),
                ).toUpperCase();
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: fullMonth.format(month),
                  excludeSemantics: true,
                  onTap: () => onMonthChanged(index),
                  child: TextButton(
                    onPressed: () => onMonthChanged(index),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      foregroundColor: Colors.white,
                    ),
                    child: Ink(
                      height: AppTheme.calendarPillHeight,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.calendarMonthSelectionFill
                            : Colors.transparent,
                        borderRadius: AppTheme.calendarMonthPillRadius,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: text.labelMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.calendarItemSpacing,
              4,
              AppTheme.calendarItemSpacing,
              AppTheme.calendarItemSpacing,
            ),
            child: Row(
              children: [
                if (income case final value?)
                  Expanded(
                    child: Material(
                      color: AppTheme.calendarExpenseSummaryFill,
                      shape:
                          Theme.of(context).cardTheme.shape ??
                          const RoundedRectangleBorder(
                            borderRadius: AppTheme.cardRadius,
                          ),
                      child: _MonthlyMovementSummary(
                        label: context.tr('Ingresos'),
                        total: value,
                        color: AppTheme.calendarIncomeSummaryAccent,
                        income: true,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: AppTheme.calendarItemSpacing),
                Expanded(
                  child: _MonthlyExpensesCard(
                    total: total,
                    hasTotal: hasTotal,
                    month: months[selected],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyExpensesCard extends StatelessWidget {
  const _MonthlyExpensesCard({
    required this.total,
    required this.hasTotal,
    required this.month,
  });

  final String total;
  final bool hasTotal;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    return MovementCardTransition(
      closedColor: AppTheme.calendarExpenseSummaryFill,
      routeSettings: RouteSettings(name: AppRoutes.analysis, arguments: month),
      pageBuilder: (context) => AnalysisPage(initialMonth: month),
      onOpenWithoutExpansion: () =>
          context.push<void>(AppRoutes.analysis, extra: month),
      closedBuilder: (context, open) => InkWell(
        onTap: open,
        child: _MonthlyMovementSummary(
          label: context.tr('Gastos'),
          total: total,
          color: hasTotal
              ? AppTheme.calendarExpenseSummaryAccent
              : AppTheme.calendarArtText,
        ),
      ),
    );
  }
}

class _MonthlyMovementSummary extends StatelessWidget {
  const _MonthlyMovementSummary({
    required this.label,
    required this.total,
    required this.color,
    this.income = false,
  });

  final String label;
  final String total;
  final Color color;
  final bool income;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          CalendarMovementIcon(income: income),
          const SizedBox(width: AppTheme.calendarItemSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: Colors.white),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    total,
                    style: AppTheme.summaryAmountStyle(
                      context,
                    ).copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthExpenses extends ConsumerWidget {
  const _MonthExpenses({
    required this.month,
    required this.hasFollowingMonth,
    required this.load,
    required this.currencySymbol,
  });

  final DateTime month;
  final bool hasFollowingMonth;
  final bool load;
  final String currencySymbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!load) return const SliverToBoxAdapter(child: SizedBox(height: 112));
    final provider = calendarMonthProvider(month);
    final state = ref.watch(provider);
    final snapshot = state.value;
    final expenses = snapshot?.movements;
    final expenseTotals = snapshot?.expenseTotals;
    final incomeTotals = snapshot?.incomeTotals;
    if (expenses == null && state.isLoading) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(36),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (expenses == null || expenses.isEmpty) {
      final hasTotals =
          (expenseTotals?.byDay.isNotEmpty ?? false) ||
          (incomeTotals?.byDay.isNotEmpty ?? false);
      final error =
          state.error ??
          (hasTotals
              ? const DecodingFailure(
                  'El resumen contiene movimientos que no se pudieron mostrar.',
                )
              : null);
      if (error == null) {
        final theme = Theme.of(context);
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Text(
              context.tr('Sin gastos este mes'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        );
      }

      final detail = error is AppFailure
          ? error.message
          : 'No pudimos cargar tus movimientos';
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        sliver: SliverToBoxAdapter(
          child: _CalendarMessage(
            icon: Icons.cloud_off_outlined,
            title: context.tr('No se pudieron cargar los gastos'),
            detail: context.tr(detail),
            action: TextButton.icon(
              onPressed: () => ref.invalidate(provider),
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('Reintentar')),
            ),
          ),
        ),
      );
    }

    final byDay = <DateTime, List<Movement>>{};
    final undated = <Movement>[];
    for (final expense in expenses) {
      final date = expense.date;
      if (date == null) {
        undated.add(expense);
      } else {
        final day = DateUtils.dateOnly(
          ref.watch(expenseTimeZoneProvider).wallTime(date),
        );
        byDay.putIfAbsent(day, () => []).add(expense);
      }
    }
    final items = <Object>[
      for (final day in byDay.keys) ...[day, ...byDay[day]!],
      if (undated.isNotEmpty) ...[context.tr('Sin definir'), ...undated],
    ];
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppTheme.calendarItemSpacing,
        0,
        AppTheme.calendarItemSpacing,
        hasFollowingMonth ? AppTheme.calendarMonthSectionSpacing : 0,
      ),
      sliver: SliverList.builder(
        itemCount: items.length,
        itemBuilder: (context, index) => switch (items[index]) {
          final DateTime day => Padding(
            key: ValueKey(day),
            padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
            child: _DayHeader(
              day: day,
              net: snapshot?.netByDay[day],
              isLoading: state.isLoading,
              loadError: snapshot != null && expenseTotals == null
                  ? context.tr('Total no disponible')
                  : null,
              currencySymbol: currencySymbol,
            ),
          ),
          final String label => Padding(
            padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          final Movement expense => Padding(
            key: ValueKey(expense.id),
            padding: const EdgeInsets.only(
              bottom: AppTheme.calendarItemSpacing,
            ),
            child: EditableMovementTile(expense: expense),
          ),
          _ => throw StateError('Unexpected calendar row'),
        },
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.net,
    required this.isLoading,
    required this.loadError,
    required this.currencySymbol,
  });

  final DateTime day;
  final DailyMovementTotal? net;
  final bool isLoading;
  final String? loadError;
  final String? currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayStyle = theme.textTheme.titleMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w400,
    );
    final dailyNet = net;
    final totalLabel = loadError != null
        ? context.tr('Total no disponible')
        : dailyNet == null
        ? (isLoading ? '…' : '—')
        : formatDailyNet(
            dailyNet.totalAmount,
            currencySymbol ?? dailyNet.currency,
            locale,
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: DateFormat('MMM d', locale).format(day),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: ' ${DateFormat('EEEE', locale).format(day)}'),
              ],
            ),
            style: dayStyle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(totalLabel, textAlign: TextAlign.end, style: dayStyle),
        ),
      ],
    );
  }
}

class _MonthArt extends StatelessWidget {
  const _MonthArt({required this.month, required this.overlapsHeader});

  final DateTime month;
  final bool overlapsHeader;

  static const _landscapes = <int, String>{
    1: '01_January.svg',
    2: '02_February.svg',
    3: '03_March.svg',
    4: '04_April.svg',
    5: '05_May.svg',
    6: '06_June.svg',
    7: '07_July.svg',
    8: '08_August.svg',
    9: '09_September.svg',
    10: '10_October.svg',
    11: '11_November.svg',
    12: '12_December.svg',
  };

  @override
  Widget build(BuildContext context) {
    final monthDate = DateTime(month.year, month.month);
    final monthName = DateFormat.MMMM(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(monthDate);
    final monthLabel =
        '${monthName[0].toUpperCase()}${monthName.substring(1)} ${monthDate.year}';
    final landscape =
        'assets/images/month_landscapes/${_landscapes[month.month] ?? _landscapes[1]}';

    final topInset = overlapsHeader ? AppTheme.calendarHeaderBottomRadius : 0.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = (constraints.maxWidth / (420 / 180)).clamp(
          AppTheme.calendarArtMinHeight,
          AppTheme.calendarArtMaxHeight,
        );
        return Semantics(
          label: monthLabel,
          image: true,
          child: SizedBox(
            width: double.infinity,
            height: height + topInset,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _LandscapeArtwork(asset: landscape),
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: 8 + topInset),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTheme.calendarArtLabelBackground,
                        borderRadius: BorderRadius.circular(
                          AppTheme.calendarArtLabelRadius,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        child: Text(
                          monthLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: AppTheme.calendarArtText,
                                letterSpacing: .2,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LandscapeArtwork extends StatelessWidget {
  const _LandscapeArtwork({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final artwork = SvgPicture.asset(
      asset,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    return ShaderMask(
      shaderCallback: AppTheme.calendarArtFade.createShader,
      blendMode: BlendMode.dstIn,
      child: reduceMotion
          ? artwork
          : Flow(
              delegate: _LandscapeParallax(
                scrollable: Scrollable.of(context),
                artworkContext: context,
              ),
              children: [RepaintBoundary(child: artwork)],
            ),
    );
  }
}

class _LandscapeParallax extends FlowDelegate {
  _LandscapeParallax({required this.scrollable, required this.artworkContext})
    : super(repaint: scrollable.position);

  final ScrollableState scrollable;
  final BuildContext artworkContext;

  @override
  BoxConstraints getConstraintsForChild(
    int index,
    BoxConstraints constraints,
  ) => BoxConstraints.tightFor(
    width: constraints.maxWidth,
    height: constraints.maxHeight + AppTheme.calendarArtParallaxTravel,
  );

  @override
  void paintChildren(FlowPaintingContext context) {
    final viewport = scrollable.context.findRenderObject() as RenderBox;
    final artwork = artworkContext.findRenderObject() as RenderBox;
    final center = artwork.localToGlobal(
      artwork.size.center(Offset.zero),
      ancestor: viewport,
    );
    final fraction = (center.dy / artwork.size.height).clamp(0.0, 1.0);
    context.paintChild(
      0,
      transform: Matrix4.translationValues(
        0,
        -fraction * AppTheme.calendarArtParallaxTravel,
        0,
      ),
    );
  }

  @override
  bool shouldRepaint(_LandscapeParallax oldDelegate) =>
      oldDelegate.scrollable != scrollable ||
      oldDelegate.artworkContext != artworkContext;
}

class _CalendarMessage extends StatelessWidget {
  const _CalendarMessage({
    required this.icon,
    required this.title,
    required this.detail,
    this.action,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.nightMuted, size: 28),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(detail, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    ),
  );
}
