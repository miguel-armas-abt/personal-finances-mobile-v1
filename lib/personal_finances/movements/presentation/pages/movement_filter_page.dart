import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/calendar_history_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_filter_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/editable_movement_tile.dart';

final _filterCategoriesProvider = FutureProvider.autoDispose((ref) async {
  final budget = await ref.watch(categoryRepositoryProvider).loadBudget();
  return {
    for (final category in budget.categories) ?category.id: category.name,
  };
});

class MovementFilterPage extends ConsumerStatefulWidget {
  const MovementFilterPage({this.preset, super.key});

  final MovementFilterPreset? preset;

  @override
  ConsumerState<MovementFilterPage> createState() => _MovementFilterPageState();
}

class _MovementFilterPageState extends ConsumerState<MovementFilterPage> {
  final _search = TextEditingController();
  late MovementSearchScope _scope;
  late MovementFilter _submitted;
  DateTimeRange? _range;
  String? _categoryId;
  String? _currency;
  bool _moreFilters = false;

  DateTime get _today => ref
      .read(expenseTimeZoneProvider)
      .wallTime(ref.read(calendarClockProvider)());

  @override
  void initState() {
    super.initState();
    final preset = widget.preset;
    final today = DateUtils.dateOnly(_today);
    _categoryId = preset?.categoryId;
    _scope = _categoryId == null
        ? MovementSearchScope.all
        : MovementSearchScope.expense;
    final month = preset?.month ?? (_categoryId == null ? null : today);
    if (month != null) {
      final start = DateTime(month.year, month.month);
      final end = DateTime(month.year, month.month + 1, 0);
      if (!start.isAfter(today)) _range = DateTimeRange(start: start, end: end);
    }
    _submitted = _criteria(ref.read(expenseTimeZoneProvider));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  MovementFilter _criteria(ExpenseTimeZone zone) {
    final range = _range;
    final search = _search.text.trim();
    return (
      scope: _scope,
      from: range == null ? null : zone.instantFromWallTime(range.start),
      to: range == null ? null : zone.endOfDay(range.end),
      text: search.isEmpty ? null : search,
      categoryId: _categoryId,
      currency: _currency,
    );
  }

  void _apply() {
    FocusScope.of(context).unfocus();
    final criteria = _criteria(ref.read(expenseTimeZoneProvider));
    setState(() => _submitted = criteria);
  }

  void _reset() {
    _search.clear();
    setState(() {
      _scope = MovementSearchScope.all;
      _range = null;
      _categoryId = null;
      _currency = null;
    });
    _apply();
  }

  Future<void> _selectRange() async {
    final today = DateUtils.dateOnly(_today);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(today.year, today.month + 1, 0),
      currentDate: today,
      initialDateRange: _range,
    );
    if (mounted && picked != null) setState(() => _range = picked);
  }

  String _scopeLabel(MovementSearchScope scope) => context.tr(switch (scope) {
    MovementSearchScope.all => 'Todos',
    MovementSearchScope.expense => 'Gastos',
    MovementSearchScope.income => 'Ingresos',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final zone = ref.watch(expenseTimeZoneProvider);
    final categories = ref.watch(_filterCategoriesProvider);
    final categoryNames = {
      ?widget.preset?.categoryId: ?widget.preset?.categoryName,
      ...?categories.value,
    };
    final provider = movementFilterProvider(_submitted);
    final results = ref.watch(provider);
    final dateLabel = _submitted.from == null
        ? null
        : _formatRange(
            zone.wallTime(_submitted.from!),
            zone.wallTime(_submitted.to!),
          );
    final appliedLabels = [
      if (_submitted.scope != MovementSearchScope.all)
        _scopeLabel(_submitted.scope),
      ?dateLabel,
      ?categoryNames[_submitted.categoryId],
      ?_submitted.currency,
      ?_submitted.text,
    ];

    return Scaffold(
      body: Column(
        children: [
          DesignGradientHeader(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 16, 12),
              child: Row(
                children: [
                  BackButton(
                    color: Colors.white,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  Expanded(
                    child: Text(
                      context.tr('Buscar movimientos'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(provider);
                      try {
                        await ref.read(provider.future);
                      } catch (_) {
                        // The results display the error.
                      }
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverToBoxAdapter(
                            child: _fields(categoryNames, categories.hasError),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Resultados'),
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (appliedLabels.isNotEmpty)
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      for (final label in appliedLabels)
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                        ...results.when(
                          loading: () => [
                            _message(
                              const Center(child: CircularProgressIndicator()),
                            ),
                          ],
                          error: (_, _) => [
                            _message(
                              Column(
                                children: [
                                  Text(
                                    context.tr(
                                      'No pudimos cargar tus movimientos',
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => ref.invalidate(provider),
                                    icon: const Icon(Icons.refresh),
                                    label: Text(context.tr('Reintentar')),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          data: (data) => _resultList(
                            data,
                            zone,
                            ref.read(provider.notifier).loadMore,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fields(Map<String, String> categoryNames, bool categoryError) {
    final range = _range;
    final currencies = _moreFilters ? ref.watch(currenciesProvider) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          maxLength: 150,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _apply(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: context.tr('Comentario o destinatario'),
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final scope in MovementSearchScope.values)
              ChoiceChip(
                label: Text(_scopeLabel(scope)),
                selected: _scope == scope,
                showCheckmark: false,
                onSelected: (_) => setState(() {
                  _scope = scope;
                  if (scope != MovementSearchScope.expense) _categoryId = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selectRange,
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  range == null
                      ? context.tr('Elegir fechas')
                      : _formatRange(range.start, range.end),
                ),
              ),
            ),
            if (range != null)
              IconButton(
                tooltip: context.tr('Quitar fechas'),
                onPressed: () => setState(() => _range = null),
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: Text(context.tr('Más filtros')),
          onExpansionChanged: (expanded) =>
              setState(() => _moreFilters = expanded),
          children: [
            if (_scope != MovementSearchScope.income) ...[
              DesignOptionPicker<String>(
                title: context.tr('Categoría'),
                options: {
                  null: context.tr('Todas las categorías'),
                  ...categoryNames,
                },
                value: _categoryId,
                onSelected: (value) => setState(() {
                  _categoryId = value;
                  if (value != null) _scope = MovementSearchScope.expense;
                }),
              ),
              if (categoryError)
                TextButton(
                  onPressed: () => ref.invalidate(_filterCategoriesProvider),
                  child: Text(context.tr('Reintentar')),
                ),
            ],
            const SizedBox(height: 8),
            DesignOptionPicker<String>(
              title: context.tr('Moneda'),
              options: {
                null: context.tr('Todas las monedas'),
                ?_currency: ?_currency,
                if (currencies?.value case final specs?)
                  for (final currency in specs) currency.code: currency.code,
              },
              value: _currency,
              onSelected: (value) => setState(() => _currency = value),
            ),
            if (currencies?.hasError == true)
              TextButton(
                onPressed: () => ref.invalidate(currenciesProvider),
                child: Text(context.tr('Reintentar')),
              ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          children: [
            TextButton(
              onPressed: _reset,
              child: Text(context.tr('Limpiar filtros')),
            ),
            FilledButton.icon(
              onPressed: _apply,
              icon: const Icon(Icons.search),
              label: Text(context.tr('Buscar')),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _resultList(
    MovementFilterResults results,
    ExpenseTimeZone zone,
    VoidCallback loadMore,
  ) {
    if (results.items.isEmpty && results.nextCursor == null) {
      return [_message(Text(context.tr('No encontramos movimientos.')))];
    }
    final locale = MaterialLocalizations.of(context);
    DateTime? day(int index) {
      final date = results.items[index].date;
      return date == null ? null : DateUtils.dateOnly(zone.wallTime(date));
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverList.builder(
          itemCount: results.items.length,
          itemBuilder: (context, index) {
            final movement = results.items[index];
            final date = day(index);
            return Column(
              key: ValueKey((movement.direction, movement.id)),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (index == 0 || date != day(index - 1))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                    child: Text(
                      date == null
                          ? context.tr('Sin fecha')
                          : locale.formatFullDate(date),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                EditableMovementTile(expense: movement),
              ],
            );
          },
        ),
      ),
      if (results.nextCursor != null)
        _message(
          results.loadingMore
              ? const Center(child: CircularProgressIndicator())
              : OutlinedButton(
                  onPressed: loadMore,
                  child: Text(
                    context.tr(
                      results.pageFailed ? 'Reintentar' : 'Cargar más',
                    ),
                  ),
                ),
        )
      else
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
    ];
  }

  Widget _message(Widget child) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.center,
        child: Semantics(liveRegion: true, child: child),
      ),
    ),
  );

  String _formatRange(DateTime start, DateTime end) {
    final locale = MaterialLocalizations.of(context);
    return '${locale.formatCompactDate(start)} – ${locale.formatCompactDate(end)}';
  }
}
