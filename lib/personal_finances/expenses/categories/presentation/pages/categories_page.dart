import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_create_menu.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_icons.dart';
import 'category_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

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
        initial: value,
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
                        : 'Actualizar categorías de gastos existentes',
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
                          (settings.value?.isNotEmpty ?? false)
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
              .watch(expenseLookbackSettingsProvider)
              .asData
              ?.value
              .assignmentLookbackDays;
          final period = days == null
              ? context.tr('Se revisan los gastos recientes.')
              : context.tr(
                  'Se revisan los gastos de los últimos {days} días.',
                  {'days': days},
                );
          return AlertDialog(
            scrollable: true,
            title: Text(
              context.tr('Actualizar categorías de gastos existentes'),
            ),
            content: Text(
              '$period ${context.tr('Si una regla coincide, se reemplazará la categoría actual.')}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.tr('Cancelar')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.tr('Aceptar')),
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
  const _CategoryEditor({required this.initial, this.createMenuBackdrop});
  final LayerLink? createMenuBackdrop;

  final List<ExpenseCategory> initial;

  @override
  ConsumerState<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends ConsumerState<_CategoryEditor> {
  @override
  Widget build(BuildContext context) {
    final categories = widget.initial;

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
      body: categories.isEmpty
          ? const _EmptyBudget()
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.categoryCardSpacing,
                    18,
                    AppTheme.categoryCardSpacing,
                    AppTheme.categoryCardSpacing,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _BudgetSummary(categories: categories),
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
            ),
    );
  }

  Future<void> _edit({ExpenseCategory? category}) {
    final categories = widget.initial;
    final controller = ref.read(categoriesControllerProvider.notifier);

    String requireCategoryId() {
      return category?.id ??
          (throw const ValidationFailure(
            'La categoría ya no está disponible.',
          ));
    }

    return Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryFormPage(
          category: category,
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
  }
}

class _EmptyBudget extends StatelessWidget {
  const _EmptyBudget();

  @override
  Widget build(BuildContext context) {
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
          dimension: 136,
          child: Icon(
            Icons.account_balance_wallet_outlined,
            size: 72,
            color: accent.withValues(alpha: .48),
          ),
        ),
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 80),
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
                    context.tr('Aún no tienes categorías'),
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
  const _BudgetSummary({required this.categories});

  final List<ExpenseCategory> categories;

  @override
  Widget build(BuildContext context) {
    final totals = <CurrencyCode, int>{};
    for (final category in categories) {
      totals.update(
        category.currency,
        (amount) => amount + category.limit.amount,
        ifAbsent: () => category.limit.amount,
      );
    }
    final amounts = totals.entries.toList()
      ..sort((first, second) => first.key.code.compareTo(second.key.code));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final amountStyle =
        (amounts.length == 1
                ? theme.textTheme.headlineLarge
                : theme.textTheme.headlineSmall)
            ?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Padding(
      key: const ValueKey('budget-summary'),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(context.tr('Presupuesto total'), style: labelStyle),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: currency, value: total) in amounts)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (amounts.length > 1 && currency.symbol != currency.code)
                      Text(currency.code, style: labelStyle),
                    Text(
                      _categoryAmount(context, total, currency),
                      style: amountStyle,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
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
    final amount = _categoryAmount(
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
    final spent = budget.amount - budget.balance;
    final balanceAmount = _categoryAmount(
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
    final fraction = budget.amount > 0
        ? (spent / budget.amount).clamp(0.0, 1.0)
        : (spent > 0 ? 1.0 : 0.0);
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
              style: theme.textTheme.titleLarge?.copyWith(
                color: budget.isExceeded ? theme.colorScheme.error : null,
                fontFeatures: const [FontFeature.tabularFigures()],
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

String _categoryAmount(
  BuildContext context,
  int amount,
  CurrencyCode currency,
) {
  final parts = formatMinorUnits(
    amount.abs(),
    precision: currency.decimalPrecision,
  ).split('.');
  final format = NumberFormat.decimalPattern(
    Localizations.localeOf(context).toLanguageTag(),
  );
  final symbols = format.symbols;
  final whole = format.format(int.parse(parts.first));
  final sign = amount < 0 ? symbols.MINUS_SIGN : '';
  final zero = symbols.ZERO_DIGIT.codeUnitAt(0);
  final fraction = parts.length == 1
      ? ''
      : symbols.DECIMAL_SEP +
            String.fromCharCodes(
              parts.last.codeUnits.map((digit) => zero + digit - 48),
            );
  final formatted = '$sign$whole$fraction';
  return currency.symbol.isEmpty ? formatted : '${currency.symbol} $formatted';
}
