import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_create_menu.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_budget_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_budget_period_picker.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_icons.dart';
import 'category_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({
    this.createMenuBackdrop,
    this.headerLeading,
    super.key,
  });

  final LayerLink? createMenuBackdrop;
  final Widget? headerLeading;

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  bool _applyingCategories = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(categoriesControllerProvider);
    final content = settings.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ListView(
        padding: const EdgeInsets.all(AppTheme.financeItemSpacing),
        children: [
          DesignNotice(
            title: context.tr('No pudimos cargar tus categorías'),
            message: error is AppFailure
                ? context.tr(error.message)
                : context.tr('Revisa tu conexión y vuelve a intentar.'),
            color: AppTheme.sand,
            ink: AppTheme.amber,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => ref.invalidate(categoriesControllerProvider),
            child: Text(context.tr('Reintentar')),
          ),
        ],
      ),
      data: (value) => _CategoryEditor(
        snapshot: value,
        createMenuBackdrop: widget.createMenuBackdrop,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignGradientHeader(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 12,
              end: AppTheme.financeItemSpacing,
            ),
            child: Row(
              children: [
                ?widget.headerLeading,
                const Spacer(),
                IconButton(
                  tooltip: context.tr(
                    _applyingCategories
                        ? 'Actualizando categorías…'
                        : 'Actualizar categorías',
                  ),
                  icon: _applyingCategories
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            color: AppTheme.calendarArtText,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.refresh),
                  color: AppTheme.calendarArtText,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    visualDensity: VisualDensity.standard,
                  ),
                  onPressed:
                      !_applyingCategories &&
                          (settings.value?.categories.isNotEmpty ?? false)
                      ? _confirmAssignment
                      : null,
                ),
              ],
            ),
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  Future<void> _confirmAssignment() async {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final days = ref
              .watch(expenseAssignmentLookbackDaysProvider)
              .asData
              ?.value;
          final period = days == null
              ? context.tr('Revisaremos tus gastos recientes.')
              : context.tr(
                  'Revisaremos tus gastos de los últimos {days} días.',
                  {'days': days},
                );
          return AlertDialog(
            scrollable: true,
            title: Text(context.tr('¿Actualizar categorías?')),
            content: Text(
              '$period ${context.tr('Algunos podrían cambiar de categoría.')}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.tr('Cancelar')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.tr('Actualizar')),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || confirmed != true || _applyingCategories) return;

    setState(() => _applyingCategories = true);
    try {
      final updated = await ref
          .read(categoriesControllerProvider.notifier)
          .assignExisting();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Gastos actualizados: {count}', {'count': updated}),
          ),
        ),
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr(failure.message))));
    } finally {
      if (mounted) setState(() => _applyingCategories = false);
    }
  }
}

class _CategoryEditor extends ConsumerStatefulWidget {
  const _CategoryEditor({required this.snapshot, this.createMenuBackdrop});
  final LayerLink? createMenuBackdrop;

  final CategoryBudgetSnapshot snapshot;

  @override
  ConsumerState<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends ConsumerState<_CategoryEditor> {
  late CategoryBudgetPeriod _period =
      widget.snapshot.categories.isNotEmpty &&
          widget.snapshot.categories.every(
            (category) => category.budgetPeriod == CategoryBudgetPeriod.annual,
          )
      ? CategoryBudgetPeriod.annual
      : CategoryBudgetPeriod.monthly;

  @override
  Widget build(BuildContext context) {
    final categories = widget.snapshot.categories
        .where((category) => category.budgetPeriod == _period)
        .toList(growable: false);
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

    return Scaffold(
      floatingActionButton: DesignCreateMenu(
        backdrop: widget.createMenuBackdrop,
        actions: [
          DesignCreateAction(
            label: context.tr('Categoría'),
            icon: const Icon(Icons.category_outlined, size: 20),
            onSelected: () => _edit(),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scrollPicker = constraints.maxHeight < 320;
          final picker = Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: CategoryBudgetPeriodPicker(
              period: _period,
              onSelected: (period) => setState(() => _period = period),
            ),
          );
          final list = _budgetList(
            categories,
            header: scrollPicker ? picker : null,
          );
          final content = reduceMotion
              ? list
              : TweenAnimationBuilder<double>(
                  key: ValueKey(_period),
                  duration: AppTheme.categoryBudgetProgressDuration,
                  tween: Tween(begin: .75, end: 1),
                  curve: Curves.easeOut,
                  builder: (context, opacity, child) =>
                      Opacity(opacity: opacity, child: child),
                  child: list,
                );
          if (scrollPicker) return content;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              picker,
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }

  Widget _budgetList(List<ExpenseCategory> categories, {Widget? header}) {
    if (categories.isEmpty) {
      return _EmptyBudget(
        period: _period,
        hasCategories: widget.snapshot.categories.isNotEmpty,
        header: header,
      );
    }

    return CustomScrollView(
      key: PageStorageKey(_period),
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.categoryCardSpacing,
            18,
            AppTheme.categoryCardSpacing,
            AppTheme.categoryCardSpacing,
          ),
          sliver: SliverToBoxAdapter(
            child: _BudgetSummary(
              totals: widget.snapshot.totals
                  .where((total) => total.period == _period)
                  .toList(growable: false),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.categoryCardSpacing,
            0,
            AppTheme.categoryCardSpacing,
            88,
          ),
          sliver: SliverList.separated(
            itemCount: categories.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTheme.categoryCardSpacing),
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryLimitCard(
                key: ValueKey(category.id ?? category.name),
                category: category,
                onTap: () => _edit(category: category),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _edit({ExpenseCategory? category}) async {
    final categories = widget.snapshot.categories;
    final controller = ref.read(categoriesControllerProvider.notifier);

    String requireCategoryId() {
      return category?.id ??
          (throw const ValidationFailure(
            'La categoría ya no está disponible.',
          ));
    }

    final savedPeriod = await Navigator.push<CategoryBudgetPeriod>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryFormPage(
          category: category,
          initialBudgetPeriod: _period,
          currency: CurrencyCode.fromCode(
            ref.read(preferencesProvider).currency,
          ),
          existingCategoryNames: [
            for (final item in categories)
              if (!identical(item, category)) item.name,
          ],
          onSave: category == null
              ? controller.createCategory
              : (updated) =>
                    controller.updateCategory(requireCategoryId(), updated),
          onDelete: category == null
              ? null
              : () => controller.deleteCategory(requireCategoryId()),
        ),
      ),
    );
    if (mounted && savedPeriod != null && savedPeriod != _period) {
      setState(() => _period = savedPeriod);
    }
  }
}

class _EmptyBudget extends StatelessWidget {
  const _EmptyBudget({
    required this.period,
    required this.hasCategories,
    this.header,
  });

  final CategoryBudgetPeriod period;
  final bool hasCategories;
  final Widget? header;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        _buildContent(context, constraints.maxHeight < 250),
  );

  Widget _buildContent(BuildContext context, bool compact) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

    final artwork = ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              accent.withValues(alpha: .14),
              accent.withValues(alpha: 0),
            ],
          ),
        ),
        child: SizedBox.square(
          dimension: compact ? 72 : 136,
          child: Icon(
            Icons.account_balance_wallet_outlined,
            size: compact ? 40 : 72,
            color: accent.withValues(alpha: .48),
          ),
        ),
      ),
    );

    return CustomScrollView(
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: compact
                ? const EdgeInsets.fromLTRB(20, 12, 20, 24)
                : const EdgeInsets.fromLTRB(24, 24, 24, 80),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reduceMotion)
                    artwork
                  else
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: kThemeChangeDuration,
                      curve: Curves.easeOut,
                      builder: (context, opacity, child) =>
                          Opacity(opacity: opacity, child: child),
                      child: artwork,
                    ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(
                      !hasCategories
                          ? 'Aún no tienes categorías'
                          : switch (period) {
                              CategoryBudgetPeriod.monthly =>
                                'Aún no tienes categorías mensuales',
                              CategoryBudgetPeriod.annual =>
                                'Aún no tienes categorías anuales',
                            },
                    ),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetSummary extends StatelessWidget {
  const _BudgetSummary({required this.totals});

  final List<CategoryBudgetTotal> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final amountStyle = AppTheme.budgetTotalAmountStyle(
      context,
      multipleCurrencies: totals.length > 1,
    );
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final total = Semantics(
      label: context.tr('Presupuesto total'),
      container: true,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          for (final total in totals)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (totals.length > 1 &&
                    total.currency.symbol != total.currency.code)
                  Text(total.currency.code, style: labelStyle),
                Text(
                  formatBudgetAmount(context, total.amount, total.currency),
                  style: amountStyle,
                ),
              ],
            ),
        ],
      ),
    );

    return Padding(
      key: const ValueKey('budget-summary'),
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          total,
          const SizedBox(height: 12),
          Divider(height: 1, color: colors.outlineVariant),
        ],
      ),
    );
  }
}

class _CategoryLimitCard extends StatelessWidget {
  const _CategoryLimitCard({
    required this.category,
    required this.onTap,
    super.key,
  });

  final ExpenseCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = normalizeCategoryName(category.name);
    final amount = formatBudgetAmount(
      context,
      category.limit.amount,
      category.currency,
    );
    final amountStyle = theme.textTheme.titleSmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final limit = Semantics(
      label: context.tr('Límite {amount}', {'amount': amount}),
      excludeSemantics: true,
      child: Text(amount, style: amountStyle, textAlign: TextAlign.end),
    );
    final heading = Row(
      children: [
        ExcludeSemantics(
          child: CategoryAvatar(name: name, icon: category.icon),
        ),
        const SizedBox(width: AppTheme.financeItemSpacing),
        Expanded(
          child: Text(
            name,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.cardRadius,
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final limitWidth = TextPainter.computeWidth(
                    text: TextSpan(text: amount, style: amountStyle),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                    locale: Localizations.localeOf(context),
                  );
                  if (limitWidth > constraints.maxWidth / 2) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [heading, const SizedBox(height: 4), limit],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: heading),
                      const SizedBox(width: AppTheme.financeItemSpacing),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: limit,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              _CategoryBudgetMeter(category: category),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBudgetMeter extends StatelessWidget {
  const _CategoryBudgetMeter({required this.category});

  final ExpenseCategory category;

  @override
  Widget build(BuildContext context) {
    final budget = category.limit;
    final balanceAmount = formatBudgetAmount(
      context,
      budget.balance.abs(),
      category.currency,
    );
    final theme = Theme.of(context);
    final palette = theme.brightness == Brightness.dark
        ? AppTheme.categoryBudgetDark
        : AppTheme.categoryBudgetLight;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final fraction = budget.usageRatio;
    final meterColor = budget.isExceeded ? palette.exceeded : palette.spent;

    Widget meter(double value) => ClipRRect(
      borderRadius: AppTheme.categoryBudgetBarRadius,
      child: SizedBox(
        width: double.infinity,
        height: AppTheme.categoryBudgetBarHeight,
        child: ColoredBox(
          color: palette.remaining,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value,
            child: ColoredBox(color: meterColor),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppTheme.financeItemSpacing,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.tr(budget.isExceeded ? 'Excedido' : 'Disponible'),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              balanceAmount,
              style: AppTheme.rowAmountStyle(context).copyWith(
                color: budget.isExceeded ? theme.colorScheme.error : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.financeItemSpacing),
        Semantics(
          label: context.tr('Presupuesto utilizado'),
          value: NumberFormat.percentPattern(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(fraction),
          child: reduceMotion
              ? meter(fraction)
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: fraction, end: fraction),
                  duration: AppTheme.categoryBudgetProgressDuration,
                  curve: Curves.easeOut,
                  builder: (context, value, _) => meter(value),
                ),
        ),
      ],
    );
  }
}
