import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/app/router/app_router.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expenses_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/editable_expense_tile.dart';

class ExpensesPage extends ConsumerWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(expensesControllerProvider);
    final controller = ref.read(expensesControllerProvider.notifier);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final criteria = state.criteria;

    ref.listen(expensesControllerProvider.select((value) => value.message), (
      _,
      message,
    ) {
      if (message != null && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr(message))));
      }
    });

    final headerAction = DesignHeaderAction.maybeOf(context);
    return Scaffold(
      appBar: headerAction == null ? null : AppBar(leading: headerAction),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: OverflowBar(
          alignment: state.hasMore
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.end,
          overflowSpacing: 8,
          children: [
            if (state.hasMore)
              OutlinedButton(
                onPressed: state.isLoadingMore ? null : controller.loadMore,
                child: Text(
                  state.isLoadingMore
                      ? context.tr('Cargando…')
                      : context.tr('Cargar más'),
                ),
              ),
            FilledButton(
              onPressed: () => context.push(AppRoutes.newExpense),
              child: Text(context.tr('+ Nuevo gasto')),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadFirstPage,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Consulta y organiza tus movimientos')),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.primaryContainer,
                            foregroundColor: colors.onPrimaryContainer,
                          ),
                          onPressed: () => _filter(context, ref, criteria),
                          child: Text(context.tr('Filtrar')),
                        ),
                        FilledButton.tonal(
                          onPressed: state.isSyncing
                              ? null
                              : () => _sync(context, ref),
                          child: Text(
                            state.isSyncing
                                ? context.tr('Sincronizando…')
                                : context.tr('Sincronizar Gmail'),
                          ),
                        ),
                      ],
                    ),
                    if (criteria.hasFilters) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (criteria.recipient case final recipient?)
                            Chip(label: Text(recipient)),
                          if (criteria.currency case final currency?)
                            Chip(label: Text(currency)),
                          TextButton(
                            onPressed: () => controller.loadFirstPage(
                              criteria: const ExpenseSearchCriteria(),
                            ),
                            child: Text(context.tr('Limpiar')),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 23),
                    Text(
                      context.tr('Movimientos recientes'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
            if (state.omittedCount > 0)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                sliver: SliverToBoxAdapter(
                  child: DesignNotice(
                    title: context.tr('Algunos gastos no se pudieron mostrar'),
                    message: context.tr(
                      'Registros con datos inválidos: {count}.',
                      {'count': state.omittedCount},
                    ),
                    color: AppTheme.sand,
                    ink: AppTheme.amber,
                  ),
                ),
              ),
            if (state.isLoading && state.expenses.isEmpty)
              SliverPadding(
                padding: AppTheme.pagePadding,
                sliver: SliverList.list(
                  children: [
                    Semantics(
                      label: context.tr('Cargando movimientos'),
                      child: const LinearProgressIndicator(),
                    ),
                    for (var index = 0; index < 4; index++)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Card(child: SizedBox(height: 62)),
                      ),
                  ],
                ),
              )
            else if (state.expenses.isEmpty)
              SliverPadding(
                padding: AppTheme.pagePadding,
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DesignNotice(
                        title: state.loadError != null
                            ? context.tr('No pudimos cargar tus gastos')
                            : criteria.hasFilters
                            ? context.tr('No hay coincidencias')
                            : context.tr('Aún no tienes gastos'),
                        message: state.loadError != null
                            ? context.tr(state.loadError!)
                            : (criteria.hasFilters
                                  ? context.tr(
                                      'Prueba otros filtros para buscar movimientos.',
                                    )
                                  : context.tr(
                                      'Registra un gasto o sincroniza tu Gmail.',
                                    )),
                        color: state.loadError == null
                            ? AppTheme.lavender
                            : AppTheme.sand,
                        ink: state.loadError == null
                            ? AppTheme.primary
                            : AppTheme.amber,
                      ),
                      if (state.loadError != null) ...[
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: controller.loadFirstPage,
                          child: Text(context.tr('Reintentar')),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: AppTheme.pagePadding,
                sliver: SliverList.builder(
                  itemCount: state.expenses.length,
                  itemBuilder: (context, index) {
                    final expense = state.expenses[index];
                    final date = expense.date;
                    final month = date == null ? null : limaWallTime(date);
                    final priorDate = index == 0
                        ? null
                        : state.expenses[index - 1].date;
                    final prev = priorDate == null
                        ? null
                        : limaWallTime(priorDate);
                    final heading =
                        index == 0 ||
                        prev?.year != month?.year ||
                        prev?.month != month?.month;
                    final period = month == null
                        ? context.tr('Sin definir')
                        : DateFormat(
                            'MMMM yyyy',
                            Localizations.localeOf(context).toLanguageTag(),
                          ).format(month);
                    return Column(
                      key: ValueKey(expense.id),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (heading) ...[
                          Text(
                            period[0].toUpperCase() + period.substring(1),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        EditableExpenseTile(expense: expense, index: index),
                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),
              ),
            if (state.loadError != null &&
                state.expenses.isNotEmpty &&
                !state.isLoading)
              SliverPadding(
                padding: AppTheme.pagePadding,
                sliver: SliverToBoxAdapter(
                  child: OutlinedButton(
                    onPressed: controller.loadFirstPage,
                    child: Text(context.tr('Reintentar')),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _filter(
    BuildContext context,
    WidgetRef ref,
    ExpenseSearchCriteria criteria,
  ) async {
    final result = await Navigator.push<ExpenseSearchCriteria>(
      context,
      MaterialPageRoute(builder: (_) => _ExpenseFilters(criteria: criteria)),
    );
    if (result == null || !context.mounted) return;
    await ref
        .read(expensesControllerProvider.notifier)
        .loadFirstPage(criteria: result);
  }

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DesignPage(
          title: context.tr('Sincronizar Gmail'),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            children: [
              Text(
                context.tr('Importa gastos detectados en correos compatibles.'),
              ),
              Consumer(
                builder: (context, ref, _) {
                  final days = ref
                      .watch(expenseLookbackSettingsProvider)
                      .asData
                      ?.value
                      .initialCheckpointLookbackDays;
                  if (days == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      context.tr(
                        'La primera sincronización busca correos de los últimos {days} días.',
                        {'days': days},
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              DesignNotice(
                title: context.tr('Permiso de lectura de Gmail'),
                message: context.tr(
                  'Google te pedirá autorización para continuar.',
                ),
              ),
              const SizedBox(height: 30),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.tr('Continuar a Google')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.tr('Cancelar')),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(expensesControllerProvider.notifier).syncFromGmail();
  }
}

class _ExpenseFilters extends ConsumerStatefulWidget {
  const _ExpenseFilters({required this.criteria});

  final ExpenseSearchCriteria criteria;

  @override
  ConsumerState<_ExpenseFilters> createState() => _ExpenseFiltersState();
}

class _ExpenseFiltersState extends ConsumerState<_ExpenseFilters> {
  late final TextEditingController _recipient = TextEditingController(
    text: widget.criteria.recipient,
  );
  late String? _currency = widget.criteria.currency;

  @override
  void dispose() {
    _recipient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final codes = {
      ?_currency,
      for (final currency
          in ref.watch(currenciesProvider).asData?.value ?? const [])
        currency.code,
    };
    return DesignPage(
      title: context.tr('Filtrar gastos'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        children: [
          Text(context.tr('Busca por destinatario y moneda')),
          const SizedBox(height: 26),
          TextField(
            controller: _recipient,
            decoration: InputDecoration(
              labelText: context.tr('Destinatario'),
              hintText: context.tr('Ej. Mercado Central'),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _apply(),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _currency ?? '',
            decoration: InputDecoration(labelText: context.tr('Moneda')),
            items: [
              DropdownMenuItem(
                value: '',
                child: DesignDropdownPlaceholder(context.tr('Sin definir')),
              ),
              for (final code in codes)
                DropdownMenuItem(value: code, child: Text(code)),
            ],
            onChanged: (value) => _currency = value == '' ? null : value,
          ),
          const SizedBox(height: 35),
          FilledButton(
            onPressed: _apply,
            child: Text(context.tr('Aplicar filtros')),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () =>
                Navigator.pop(context, const ExpenseSearchCriteria()),
            child: Text(context.tr('Limpiar filtros')),
          ),
        ],
      ),
    );
  }

  void _apply() {
    final recipient = _recipient.text.trim();
    Navigator.pop(
      context,
      ExpenseSearchCriteria(
        recipient: recipient.isEmpty ? null : recipient,
        currency: _currency,
        categoryId: widget.criteria.categoryId,
        from: widget.criteria.from,
        to: widget.criteria.to,
      ),
    );
  }
}
