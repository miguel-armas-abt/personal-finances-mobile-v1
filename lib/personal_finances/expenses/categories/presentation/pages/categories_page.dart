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
import 'category_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({this.createMenuBackdrop, super.key});

  final LayerLink? createMenuBackdrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(categoriesControllerProvider);
    final content = settings.when(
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
        createMenuBackdrop: createMenuBackdrop,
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
                ?DesignHeaderAction.maybeOf(context),
                const Spacer(),
                PopupMenuButton<VoidCallback>(
                  tooltip: context.tr('Abrir menú de acciones'),
                  position: PopupMenuPosition.under,
                  icon: const Icon(Icons.more_vert),
                  iconColor: AppTheme.calendarArtText,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    visualDensity: VisualDensity.standard,
                  ),
                  enabled: settings.asData?.value.isNotEmpty ?? false,
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => _confirmAssignment(context, ref),
                      child: Text(context.tr('Aplicar categorías')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  Future<void> _confirmAssignment(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(categoriesControllerProvider.notifier);
    final updated = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => _AssignmentPage(
          onApply: (overwrite) =>
              controller.assignExisting(overwriteExistingCategories: overwrite),
        ),
      ),
    );
    if (!context.mounted || updated == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('Gastos actualizados: {count}', {'count': updated}),
        ),
      ),
    );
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
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.financeItemSpacing,
                18,
                AppTheme.financeItemSpacing,
                88,
              ),
              children: [
                for (final category in categories) ...[
                  _CategoryLimitCard(
                    key: category.id == null ? null : ValueKey(category.id),
                    category: category,
                    onTap: () => _edit(category: category),
                  ),
                  const SizedBox(height: AppTheme.financeItemSpacing),
                ],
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
          onRename: category == null
              ? null
              : (updated, updateExistingExpenses) => controller.updateCategory(
                  requireCategoryId(),
                  updated,
                  updateExistingExpenses: updateExistingExpenses,
                ),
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
    final avatarTone = theme.brightness == Brightness.dark
        ? AppTheme.categoryAvatarDark
        : AppTheme.categoryAvatarLight;
    final name = normalizeCategoryName(category.name);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: avatarTone.background,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: SizedBox.square(
                        dimension: 42,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              name.characters.take(2).toString(),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: avatarTone.foreground,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      overflowAlignment: OverflowBarAlignment.end,
                      spacing: 8,
                      overflowSpacing: 4,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          child: Text(name, style: theme.textTheme.titleMedium),
                        ),
                        ExcludeSemantics(
                          child: Text(
                            _categoryAmount(
                              context,
                              category.limit.amount,
                              category.currency,
                            ),
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
    final spentAmount = _categoryAmount(context, spent, category.currency);
    final limitAmount = _categoryAmount(
      context,
      budget.amount,
      category.currency,
    );
    final balanceAmount = _categoryAmount(
      context,
      budget.balance.abs(),
      category.currency,
    );
    final theme = Theme.of(context);
    final palette = theme.brightness == Brightness.dark
        ? AppTheme.categoryBudgetDark
        : AppTheme.categoryBudgetLight;
    final mediaQuery = MediaQuery.of(context);
    final reduceMotion =
        mediaQuery.disableAnimations ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final amountStyle = (theme.textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    final usesAccentSurface =
        budget.isExceeded || (spent > 0 && budget.balance <= 0);
    final Color background;
    final Widget bar;
    if (budget.isExceeded) {
      background = palette.exceeded.background;
      bar = _BudgetAmount(
        '+$balanceAmount',
        style: amountStyle.copyWith(color: palette.exceeded.foreground),
        alignment: Alignment.center,
      );
    } else if (spent <= 0) {
      background = palette.remaining.background;
      bar = const SizedBox(height: AppTheme.categoryBudgetBarHeight);
    } else if (budget.balance <= 0) {
      background = palette.spent.background;
      bar = _BudgetAmount(
        spentAmount,
        style: amountStyle.copyWith(color: palette.spent.foreground),
      );
    } else {
      background = palette.remaining.background;
      bar = _SplitCategoryBudgetBar(
        fraction: spent / budget.amount,
        spent: _BudgetAmount(
          spentAmount,
          style: amountStyle.copyWith(color: palette.spent.foreground),
        ),
        remaining: _BudgetAmount(
          balanceAmount,
          style: amountStyle.copyWith(color: palette.remaining.foreground),
          alignment: AlignmentDirectional.centerEnd,
        ),
        spentColor: palette.spent.background,
        reduceMotion: reduceMotion,
      );
    }

    return Semantics(
      excludeSemantics: true,
      label: context.tr('Gastado {spent} de {limit}', {
        'spent': spentAmount,
        'limit': limitAmount,
      }),
      value: context.tr(
        budget.isExceeded ? 'Excedido por {amount}' : 'Disponible {amount}',
        {'amount': balanceAmount},
      ),
      child: ClipRRect(
        borderRadius: AppTheme.categoryBudgetBarRadius,
        child: AnimatedContainer(
          key: ValueKey((theme.brightness, usesAccentSurface)),
          duration: reduceMotion
              ? Duration.zero
              : AppTheme.categoryBudgetColorDuration,
          curve: Curves.easeOut,
          color: background,
          child: bar,
        ),
      ),
    );
  }
}

class _SplitCategoryBudgetBar extends StatelessWidget {
  const _SplitCategoryBudgetBar({
    required this.fraction,
    required this.spent,
    required this.remaining,
    required this.spentColor,
    required this.reduceMotion,
  });

  final double fraction;
  final _BudgetAmount spent;
  final _BudgetAmount remaining;
  final Color spentColor;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.localeOf(context);

    double requiredWidth(_BudgetAmount label) {
      final painter = TextPainter(
        text: TextSpan(text: label.amount, style: label.style),
        textDirection: direction,
        textScaler: textScaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final width = painter.width.ceilToDouble() + 2 * _BudgetAmount.inset;
      painter.dispose();
      return width;
    }

    final spentWidth = requiredWidth(spent);
    final remainingWidth = requiredWidth(remaining);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (spentWidth + remainingWidth > width) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: spentColor, child: spent),
              remaining,
            ],
          );
        }

        Widget buildBar(double displayedFraction) {
          final divider = (displayedFraction * width).clamp(
            spentWidth,
            width - remainingWidth,
          );
          return Stack(
            children: [
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: divider,
                child: ColoredBox(color: spentColor),
              ),
              Row(
                children: [
                  SizedBox(width: divider, child: spent),
                  Expanded(child: remaining),
                ],
              ),
            ],
          );
        }

        if (reduceMotion) return buildBar(fraction);
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: fraction, end: fraction),
          duration: AppTheme.categoryBudgetProgressDuration,
          curve: Curves.easeOut,
          builder: (context, displayedFraction, _) =>
              buildBar(displayedFraction),
        );
      },
    );
  }
}

class _BudgetAmount extends StatelessWidget {
  const _BudgetAmount(
    this.amount, {
    required this.style,
    this.alignment = AlignmentDirectional.centerStart,
  });

  static const inset = 8.0;

  final String amount;
  final TextStyle style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      minHeight: AppTheme.categoryBudgetBarHeight,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: inset, vertical: 4),
      child: Align(
        alignment: alignment,
        heightFactor: 1,
        child: Text(amount, style: style),
      ),
    ),
  );
}

class _AssignmentPage extends ConsumerStatefulWidget {
  const _AssignmentPage({required this.onApply});

  final Future<int> Function(bool overwrite) onApply;

  @override
  ConsumerState<_AssignmentPage> createState() => _AssignmentPageState();
}

class _AssignmentPageState extends ConsumerState<_AssignmentPage> {
  bool _overwrite = false;
  bool _applying = false;

  @override
  Widget build(BuildContext context) {
    final days = ref
        .watch(expenseLookbackSettingsProvider)
        .asData
        ?.value
        .assignmentLookbackDays;
    return PopScope<int>(
      canPop: !_applying,
      child: DesignPage(
        title: context.tr('Aplicar categorías'),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                children: [
                  if (days != null) ...[
                    Text(
                      context.tr(
                        'Se revisan los gastos de los últimos {days} días.',
                        {'days': days},
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Card(
                    child: SwitchListTile(
                      title: Text(
                        context.tr('Reemplazar categorías existentes'),
                      ),
                      value: _overwrite,
                      onChanged: _applying
                          ? null
                          : (value) => setState(() => _overwrite = value),
                    ),
                  ),
                ],
              ),
            ),
            DesignConfirmButton(
              label: context.tr(
                _applying ? 'Aplicando…' : 'Aplicar categorías',
              ),
              inProgress: _applying,
              onPressed: _apply,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apply() async {
    if (_applying) return;
    setState(() => _applying = true);
    try {
      final count = await widget.onApply(_overwrite);
      if (mounted) Navigator.pop(context, count);
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr(failure.message))));
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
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
