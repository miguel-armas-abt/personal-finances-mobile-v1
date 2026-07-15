import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/router/app_routes.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/unsaved_changes_guard.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_budget_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_budget_period_picker.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_icons.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/category_matching_summary.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({
    required this.currency,
    this.category,
    this.initialBudgetPeriod = CategoryBudgetPeriod.monthly,
    this.onSave,
    this.onDelete,
    this.existingCategoryNames = const [],
    super.key,
  });

  final CurrencyCode currency;
  final ExpenseCategory? category;
  final CategoryBudgetPeriod initialBudgetPeriod;
  final List<String> existingCategoryNames;
  final Future<void> Function(CategoryDraft)? onSave;
  final Future<void> Function()? onDelete;

  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _form = GlobalKey<FormState>();
  final _matches = ExpansibleController();
  final _recipientGroup = ExpansibleController();
  final _amountGroup = ExpansibleController();
  final _timeGroup = ExpansibleController();
  final _daysGroup = ExpansibleController();
  CurrencyCode? _chosenCurrency;
  late CategoryBudgetPeriod _budgetPeriod =
      widget.category?.budgetPeriod ?? widget.initialBudgetPeriod;
  final _limitDrafts = <CategoryBudgetPeriod, String>{};
  late CategoryIcon _icon = widget.category?.icon ?? const CategoryIcon();
  bool _showMatchingSummary = true;
  CurrencyCode get _currency =>
      _chosenCurrency ?? widget.category?.currency ?? widget.currency;
  late final _name = TextEditingController(
    text: widget.category?.name.toUpperCase() ?? '',
  );
  static final _uppercaseName = TextInputFormatter.withFunction((_, value) {
    if (!value.composing.isCollapsed) return value;

    final text = value.text.toUpperCase();
    if (text == value.text) return value;

    int uppercaseOffset(int offset) =>
        value.text.substring(0, offset).toUpperCase().length;
    final selection = value.selection;
    return value.copyWith(
      text: text,
      selection: selection.isValid
          ? selection.copyWith(
              baseOffset: uppercaseOffset(selection.baseOffset),
              extentOffset: uppercaseOffset(selection.extentOffset),
            )
          : selection,
    );
  });
  late final _limit = TextEditingController(
    text: _amountText(widget.category?.limit.amount),
  );
  late final _recipientRows = [
    if (widget.category?.recipientPatterns.isNotEmpty != true) _RecipientRow(),
    for (final pattern
        in widget.category?.recipientPatterns ?? const <RecipientPattern>[])
      _RecipientRow(pattern.value, pattern.code),
  ];
  late final _days = {...?widget.category?.matching?.days};
  late final _amount = TextEditingController(
    text: _amountText(widget.category?.matching?.amount?.value),
  );
  late final _amountUpper = TextEditingController(
    text: _amountText(widget.category?.matching?.amount?.upperValue),
  );
  late AmountMatchOperator? _amountOperator =
      widget.category?.matching?.amount?.operator;
  late TimeMatchOperator? _timeOperator =
      widget.category?.matching?.time?.operator;
  late int? _time = widget.category?.matching?.time?.value;
  late int? _timeUpper = widget.category?.matching?.time?.upperValue;
  bool _saving = false;
  bool _validateTime = false;

  String? _amountText(int? value) => value == null
      ? null
      : formatMinorUnits(value, precision: _currency.decimalPrecision);

  late final Object _initialDraft;

  Object get _draft => (
    _name.text,
    _currency.code,
    _budgetPeriod,
    _limit.text,
    _icon,
    _amountOperator,
    _amount.text,
    _amountUpper.text,
    _timeOperator,
    _time,
    _timeUpper,
  );
  late final List<(String, RecipientPatternCode?)> _initialRecipients;
  late final Set<int> _initialDays;

  List<(String, RecipientPatternCode?)> get _recipientsDraft => [
    for (final row in _recipientRows)
      if (row.text.isNotEmpty || row.operator != null) (row.text, row.operator),
  ];

  @override
  void initState() {
    super.initState();
    _initialDraft = _draft;
    _initialRecipients = _recipientsDraft;
    _initialDays = Set.of(_days);
  }

  @override
  void dispose() {
    _matches.dispose();
    _recipientGroup.dispose();
    _amountGroup.dispose();
    _timeGroup.dispose();
    _daysGroup.dispose();
    _name.dispose();
    _limit.dispose();
    _amount.dispose();
    _amountUpper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final editing = category != null;
    final currencies = ref.watch(currenciesProvider);
    final matching = _buildMatching(
      includeAmount: _amountError() == null,
      includeTime: _timeError() == null,
    );
    final clauses = categoryMatchingClauses(
      context,
      currency: _currency,
      recipientPatterns: _currentRecipients,
      matching: matching,
    );
    return UnsavedChangesGuard<void>(
      hasChanges:
          _initialDraft != _draft ||
          !listEquals(_initialRecipients, _recipientsDraft) ||
          !setEquals(_initialDays, _days),
      saving: _saving,
      child: DesignPage(
        title: context.tr(editing ? 'Editar categoría' : 'Nueva categoría'),
        actions: [
          if (widget.onDelete != null)
            DesignDeleteButton(
              label: context.tr('Eliminar categoría'),
              onPressed: _saving ? null : _confirmDelete,
            ),
        ],
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _form,
                onChanged: () => setState(() {}),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _name,
                            builder: (context, value, _) => CategoryIconPicker(
                              name: value.text,
                              icon: _icon,
                              enabled: !_saving,
                              onSelected: (choice) => setState(() {
                                _icon = choice;
                              }),
                            ),
                          ),
                          const SizedBox(width: AppTheme.financeItemSpacing),
                          Expanded(
                            child: TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.done,
                              minLines: 1,
                              maxLines: 3,
                              inputFormatters: [
                                FilteringTextInputFormatter.singleLineFormatter,
                                _uppercaseName,
                              ],
                              enabled: !_saving,
                              decoration: InputDecoration(
                                labelText: context.tr('Nombre'),
                                hintText: context.tr('Ej. Ocio'),
                              ),
                              validator: (value) {
                                final name = normalizeCategoryName(value ?? '');
                                if (name.isEmpty) {
                                  return context.tr('Campo requerido.');
                                }
                                if (name ==
                                    normalizeCategoryName(
                                      widget.category?.name ?? '',
                                    )) {
                                  return null;
                                }
                                return widget.existingCategoryNames.any(
                                      (existing) =>
                                          normalizeCategoryName(existing) ==
                                          name,
                                    )
                                    ? context.tr(
                                        'Ya tienes una categoría con ese nombre.',
                                      )
                                    : null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      Semantics(
                        header: true,
                        child: Text(
                          context.tr('Periodicidad'),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CategoryBudgetPeriodPicker(
                        period: _budgetPeriod,
                        onSelected: _saving ? null : _selectBudgetPeriod,
                      ),
                      const SizedBox(height: 11),
                      _budgetFields(currencies),
                      if (category case ExpenseCategory(
                        :final name,
                        id: final String categoryId,
                      )) ...[
                        const SizedBox(height: 8),
                        Material(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          borderRadius: AppTheme.controlRadius,
                          child: ListTile(
                            enabled: !_saving,
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppTheme.controlRadius,
                            ),
                            leading: const Icon(Icons.receipt_long_outlined),
                            title: Text(context.tr('Ver gastos')),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _saving
                                ? null
                                : () async {
                                    FocusScope.of(context).unfocus();
                                    await context.push<void>(
                                      AppRoutes.movementFilters,
                                      extra: MovementFilterPreset(
                                        categoryId: categoryId,
                                        categoryName: name,
                                      ),
                                    );
                                  },
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      ExpansionTile(
                        controller: _matches,
                        onExpansionChanged: (expanded) {
                          if (!expanded) {
                            _resetIncompleteCondition(_amountGroup);
                            _resetIncompleteCondition(_timeGroup);
                          }
                        },
                        maintainState: true,
                        expansionAnimationStyle: _expansionAnimation,
                        enabled: !_saving,
                        tilePadding: EdgeInsets.zero,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        leading: const Icon(Icons.tune),
                        title: Text(context.tr('Coincidencias')),
                        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (clauses.isNotEmpty) ...[
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: _saving
                                    ? null
                                    : () => setState(() {
                                        _showMatchingSummary =
                                            !_showMatchingSummary;
                                      }),
                                icon: Icon(
                                  _showMatchingSummary
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  context.tr(
                                    _showMatchingSummary
                                        ? 'Ocultar resumen'
                                        : 'Mostrar resumen',
                                  ),
                                ),
                              ),
                            ),
                            _animateCondition(
                              _showMatchingSummary
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: CategoryMatchingSummary(
                                        clauses: clauses,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                          _conditionGroup(
                            'Destinatario',
                            _recipientFields(context),
                            controller: _recipientGroup,
                            configured: _currentRecipients.isNotEmpty,
                          ),
                          _conditionGroup(
                            'Monto',
                            _amountFields(context),
                            controller: _amountGroup,
                            configured:
                                _amountOperator != null &&
                                _amountError() == null,
                          ),
                          _conditionGroup(
                            'Horario del gasto',
                            _timeFields(context),
                            controller: _timeGroup,
                            configured:
                                _timeOperator != null && _timeError() == null,
                          ),
                          _conditionGroup(
                            'Días',
                            _dayFields(context),
                            controller: _daysGroup,
                            configured: _days.isNotEmpty,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            DesignConfirmButton(
              label: context.tr(_saving ? 'Guardando…' : 'Guardar'),
              inProgress: _saving,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Duration get _transitionDuration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180);

  Widget _animateCondition(Widget child) {
    final duration = _transitionDuration;
    if (duration == Duration.zero) return child;
    return AnimatedSize(
      duration: duration,
      alignment: Alignment.topCenter,
      child: child,
    );
  }

  AnimationStyle get _expansionAnimation =>
      AnimationStyle(duration: _transitionDuration, curve: Curves.easeOutCubic);

  void _collapseOtherConditions(ExpansibleController opened) {
    for (final group in [
      _recipientGroup,
      _amountGroup,
      _timeGroup,
      _daysGroup,
    ]) {
      if (group != opened && group.isExpanded) group.collapse();
    }
  }

  void _selectBudgetPeriod(CategoryBudgetPeriod period) {
    if (period == _budgetPeriod) return;
    setState(() {
      _limitDrafts[_budgetPeriod] = _limit.text;
      _budgetPeriod = period;
      _limit.text = _limitDrafts[period] ?? '';
    });
  }

  Widget _budgetFields(AsyncValue<List<CurrencyCode>> catalog) => LayoutBuilder(
    builder: (context, constraints) {
      final choices = {
        _currency.code: _currency,
        for (final currency in catalog.asData?.value ?? const <CurrencyCode>[])
          currency.code: currency,
      };
      final budget = _amountField(_limit, switch (_budgetPeriod) {
        CategoryBudgetPeriod.monthly => 'Presupuesto mensual',
        CategoryBudgetPeriod.annual => 'Presupuesto anual',
      }, currencySymbol: choices[_currency.code]!.symbol);
      final currency = _currencyField(catalog, choices);
      if (constraints.maxWidth < MediaQuery.textScalerOf(context).scale(300)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [budget, const SizedBox(height: 8), currency],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: budget),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: currency),
        ],
      );
    },
  );

  double _operatorWidth(String label, {FontWeight? weight}) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: weight),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width + 56;
  }

  Widget _currencyField(
    AsyncValue<List<CurrencyCode>> catalog,
    Map<String, CurrencyCode> choices,
  ) {
    final displayCurrency = choices[_currency.code]!;
    String label(CurrencyCode currency) =>
        currency.symbol.isEmpty || currency.symbol == currency.code
        ? currency.code
        : '${currency.code} · ${currency.symbol}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignOptionPicker<CurrencyCode>(
          title: context.tr('Moneda'),
          showLabel: true,
          options: {
            for (final currency in choices.values) currency: label(currency),
          },
          value: displayCurrency,
          displayAsDefault: _chosenCurrency == null && widget.category == null,
          enabled: !_saving && choices.length > 1,
          onSelected: (selected) {
            if (selected != null) setState(() => _chosenCurrency = selected);
          },
        ),
        if (catalog.hasError)
          TextButton(
            onPressed: _saving
                ? null
                : () => ref.invalidate(currenciesProvider),
            child: Text(context.tr('Reintentar')),
          ),
      ],
    );
  }

  Widget _conditionGroup(
    String label,
    List<Widget> fields, {
    required ExpansibleController controller,
    required bool configured,
  }) => ExpansionTile(
    key: ValueKey(label),
    shape: const Border(),
    collapsedShape: const Border(),
    controller: controller,
    onExpansionChanged: (expanded) {
      if (expanded) {
        _collapseOtherConditions(controller);
      } else {
        _resetIncompleteCondition(controller);
      }
    },
    maintainState: true,
    enabled: !_saving,
    expansionAnimationStyle: _expansionAnimation,
    title: Row(
      children: [
        Flexible(child: Text(context.tr(label))),
        AnimatedSwitcher(
          duration: _transitionDuration,
          child: configured
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppTheme.calendarSelectionBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Icon(
                        Icons.check,
                        size: 14,
                        color: AppTheme.calendarSelectionIcon,
                        semanticLabel: context.tr('Configurada'),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
    childrenPadding: EdgeInsets.fromLTRB(
      controller == _daysGroup ? 0 : 16,
      4,
      controller == _daysGroup ? 0 : 16,
      16,
    ),
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    children: fields,
  );

  List<Widget> _recipientFields(BuildContext context) => [
    for (final row in _recipientRows)
      Padding(
        key: ObjectKey(row),
        padding: const EdgeInsets.only(bottom: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            borderRadius: AppTheme.controlRadius,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _recipientFieldsForRow(context, row),
          ),
        ),
      ),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: _saving
            ? null
            : () => setState(() => _recipientRows.add(_RecipientRow())),
        icon: const Icon(Icons.add),
        label: Text(context.tr('Agregar coincidencia')),
      ),
    ),
  ];

  Widget _recipientFieldsForRow(BuildContext context, _RecipientRow row) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final options = {
            null: context.tr('Sin definir'),
            RecipientPatternCode.contains: context.tr('Contiene'),
            RecipientPatternCode.notContains: context.tr('No contiene'),
          };
          final selected = row.operator;
          final operator = DesignOptionPicker<RecipientPatternCode>(
            key: const ValueKey('recipient operator'),
            enabled: !_saving,
            title: context.tr('Destinatario'),
            options: options,
            value: selected,
            fallback: context.tr('Sin definir'),
            displayAsDefault: row.operator == null,
            onSelected: (value) => setState(() => row.operator = value),
          );
          final input = TextFormField(
            key: const ValueKey('recipient text'),
            initialValue: row.text,
            enabled: !_saving,
            decoration: InputDecoration(
              label: Text(
                context.tr('Texto'),
                semanticsLabel: context.tr('Texto del destinatario'),
              ),
              suffixIcon: IconButton(
                tooltip: context.tr('Eliminar coincidencia'),
                icon: const Icon(Icons.delete_outline),
                onPressed: _saving
                    ? null
                    : () => setState(() => _recipientRows.remove(row)),
              ),
            ),
            onChanged: (value) => setState(() => row.text = value),
            validator: (_) => _recipientError(row),
          );
          final operatorWidth = _operatorWidth(
            options[selected]!,
            weight: row.operator == null ? FontWeight.normal : null,
          );
          final inputWidth = MediaQuery.textScalerOf(context).scale(96);
          if (constraints.maxWidth < operatorWidth + inputWidth + 8) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [operator, const SizedBox(height: 8), input],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: operatorWidth, child: operator),
              const SizedBox(width: 8),
              Expanded(child: input),
            ],
          );
        },
      );

  Widget _operatorChoices<T>({
    required Key key,
    required Map<T?, String> options,
    required T? value,
    required ValueChanged<T?> onSelected,
  }) => Wrap(
    key: key,
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final option in options.entries)
        ChoiceChip(
          label: Text(option.value),
          selected: option.key == value,
          selectedColor: AppTheme.calendarSelectionBackground,
          checkmarkColor: AppTheme.calendarSelectionIcon,
          labelStyle: option.key == value
              ? const TextStyle(color: Colors.white)
              : null,
          onSelected: _saving
              ? null
              : (selected) {
                  if (selected) onSelected(option.key);
                },
        ),
    ],
  );

  List<Widget> _amountFields(BuildContext context) {
    final operator = _amountOperator;
    final between = operator == AmountMatchOperator.between;
    return [
      _operatorChoices(
        key: const ValueKey('amount operator'),
        options: {
          null: context.tr('Sin definir'),
          for (final option in AmountMatchOperator.values)
            option: _amountLabel(context, option),
        },
        value: operator,
        onSelected: (value) {
          if (value == null) {
            _resetAmount();
          } else {
            setState(() => _amountOperator = value);
          }
        },
      ),
      _animateCondition(
        operator == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  key: const ValueKey('amount values'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _amountField(
                        _amount,
                        between ? 'Desde' : 'Monto',
                        updatesSummary: true,
                      ),
                    ),
                    if (between) ...[
                      _rangeConjunction,
                      Expanded(
                        child: _amountField(
                          _amountUpper,
                          'Hasta',
                          lowerBound: _amount,
                          updatesSummary: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    ];
  }

  Widget get _rangeConjunction => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
    child: Text(context.tr('y')),
  );

  List<Widget> _timeFields(BuildContext context) {
    final operator = _timeOperator;
    final between = operator == TimeMatchOperator.between;
    return [
      _operatorChoices(
        key: const ValueKey('time operator'),
        options: {
          null: context.tr('Sin definir'),
          for (final option in TimeMatchOperator.values)
            option: _timeLabel(context, option),
        },
        value: operator,
        onSelected: (value) {
          if (value == null) {
            _resetTime();
          } else {
            setState(() => _timeOperator = value);
          }
        },
      ),
      _animateCondition(
        operator == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _clockField(between ? 'Hora inicial' : 'Hora', _time),
                        if (between)
                          _clockField('Hora final', _timeUpper, upper: true),
                      ],
                    ),
                    if (between &&
                        _time != null &&
                        _timeUpper != null &&
                        _time! > _timeUpper!)
                      Text(context.tr('El intervalo cruza medianoche.')),
                    if (_validateTime)
                      if (_timeError() case final message?)
                        Text(
                          context.tr(message),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                  ],
                ),
              ),
      ),
    ];
  }

  List<Widget> _dayFields(BuildContext context) {
    final language = Localizations.localeOf(context).toLanguageTag();
    final dateFormat = DateFormat.EEEE(language);
    return [
      LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth >= 336 ? 48.0 : 44.0;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth >= 7 * cellWidth
                    ? 7 * cellWidth
                    : 4 * cellWidth,
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                runSpacing: 8,
                children: [
                  for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                    _dayButton(
                      day,
                      dateFormat.format(DateTime.utc(2024, 1, day)),
                      cellWidth,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ];
  }

  Widget _dayButton(int day, String name, double width) {
    final selected = _days.contains(day);
    final colors = Theme.of(context).colorScheme;
    final initial = name.characters.first.toUpperCase();
    return Semantics(
      selected: selected,
      child: Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: SizedBox(
          height: 48,
          width: width,
          child: TextButton(
            style: TextButton.styleFrom(
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              foregroundColor: selected
                  ? AppTheme.calendarSelectionIcon
                  : colors.onSurface,
            ),
            onPressed: _saving
                ? null
                : () => setState(() {
                    if (selected) {
                      _days.remove(day);
                    } else {
                      _days.add(day);
                    }
                  }),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? AppTheme.calendarSelectionBackground
                    : colors.surfaceContainerHighest,
                border: Border.all(
                  color: selected
                      ? AppTheme.calendarSelectionBackground
                      : colors.outlineVariant,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(initial, semanticsLabel: name),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _amountField(
    TextEditingController controller,
    String label, {
    String? currencySymbol,
    TextEditingController? lowerBound,
    bool updatesSummary = false,
  }) => TextFormField(
    controller: controller,
    enabled: !_saving,
    decoration: InputDecoration(
      labelText: context.tr(label),
      errorMaxLines: 3,
      errorText:
          _isAmountRangeReversed(
            lowerBound == null ? null : _parseAmount(lowerBound.text),
            _parseAmount(controller.text),
          )
          ? context.tr('El monto superior debe ser mayor o igual al inferior.')
          : null,
      prefixText: '${currencySymbol ?? _currency.symbol} ',
    ),
    keyboardType: TextInputType.numberWithOptions(
      decimal: _currency.decimalPrecision > 0,
    ),
    onChanged: updatesSummary ? (_) => setState(() {}) : null,
    validator: (value) {
      final input = value ?? '';
      final amount = _parseAmount(input);
      if (amount == null &&
          (tryParseMinorUnits(input.replaceAll(',', '.'), precision: 4) ?? 0) >
              0) {
        final precision = _currency.decimalPrecision;
        return precision == 0
            ? context.tr('Ingresa un monto sin decimales.')
            : context.tr('Usa hasta {digits} decimales.', {
                'digits': precision,
              });
      }
      if (amount == null || amount <= 0) {
        return context.tr('Ingresa un monto mayor a cero.');
      }
      return null;
    },
  );

  Widget _clockField(String label, int? minutes, {bool upper = false}) {
    final caption = context.tr(label);
    final time = minutes == null
        ? null
        : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
    return OutlinedButton.icon(
      onPressed: _saving ? null : () => _pickTime(minutes, upper: upper),
      icon: const Icon(Icons.schedule, size: 18),
      label: Text(
        time ?? caption,
        semanticsLabel: time == null ? caption : '$caption $time',
      ),
    );
  }

  int? _parseAmount(String value) => tryParseMinorUnits(
    value.replaceAll(',', '.'),
    precision: _currency.decimalPrecision,
  );

  String? _timeError() {
    if (_timeOperator == null) return null;
    if (_time == null ||
        (_timeOperator == TimeMatchOperator.between && _timeUpper == null)) {
      return 'Selecciona las horas del intervalo.';
    }
    if (_timeOperator == TimeMatchOperator.between && _time == _timeUpper) {
      return 'Las horas del intervalo deben ser distintas.';
    }
    return null;
  }

  Future<void> _pickTime(int? current, {required bool upper}) async {
    final initial = current ?? (upper ? 17 * 60 : 8 * 60);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (!mounted || picked == null) return;
    setState(() {
      final minutes = picked.hour * 60 + picked.minute;
      if (upper) {
        _timeUpper = minutes;
      } else {
        _time = minutes;
      }
    });
  }

  String? _recipientError(_RecipientRow row) {
    final text = row.text.trim();
    if (text.isEmpty) {
      return row.existing ? context.tr('Campo requerido.') : null;
    }
    final code = row.operator;
    if (code == null) return context.tr('Selecciona una condición.');
    final duplicate = _recipientRows.any(
      (other) =>
          !identical(other, row) &&
          other.operator == code &&
          other.text.trim() == text,
    );
    return duplicate ? context.tr('Esta coincidencia ya existe.') : null;
  }

  List<RecipientPattern> get _currentRecipients => [
    for (final row in _recipientRows)
      if (row.text.trim().isNotEmpty && row.operator != null)
        RecipientPattern(code: row.operator!, value: row.text.trim()),
  ];

  void _resetIncompleteCondition(ExpansibleController group) {
    if (group == _amountGroup &&
        _amountOperator != null &&
        (_amount.text.trim().isEmpty ||
            (_amountOperator == AmountMatchOperator.between &&
                _amountUpper.text.trim().isEmpty))) {
      _resetAmount();
    }
    if (group == _timeGroup &&
        _timeOperator != null &&
        (_time == null ||
            (_timeOperator == TimeMatchOperator.between &&
                _timeUpper == null))) {
      _resetTime();
    }
  }

  void _resetAmount() {
    setState(() {
      _amountOperator = null;
      _amount.clear();
      _amountUpper.clear();
    });
  }

  void _resetTime() {
    setState(() {
      _timeOperator = null;
      _time = null;
      _timeUpper = null;
      _validateTime = false;
    });
  }

  bool _isAmountRangeReversed(int? lower, int? upper) =>
      lower != null && upper != null && lower > 0 && upper > 0 && upper < lower;

  String? _amountError() {
    if (_amountOperator == null) return null;
    final lower = _parseAmount(_amount.text);
    final upper = _parseAmount(_amountUpper.text);
    if (lower == null || lower <= 0) {
      return 'Ingresa un monto mayor a cero.';
    }
    if (_amountOperator == AmountMatchOperator.between &&
        (upper == null || upper <= 0 || _isAmountRangeReversed(lower, upper))) {
      return 'El monto superior debe ser mayor o igual al inferior.';
    }
    return null;
  }

  CategoryMatching _buildMatching({
    bool includeAmount = true,
    bool includeTime = true,
  }) {
    final amountOperator = includeAmount ? _amountOperator : null;
    final timeOperator = includeTime ? _timeOperator : null;
    return CategoryMatching(
      amount: amountOperator == null
          ? null
          : CategoryAmountCondition(
              operator: amountOperator,
              value: _parseAmount(_amount.text)!,
              upperValue: amountOperator == AmountMatchOperator.between
                  ? _parseAmount(_amountUpper.text)
                  : null,
            ),
      time: timeOperator == null
          ? null
          : CategoryTimeCondition(
              operator: timeOperator,
              value: _time!,
              upperValue: timeOperator == TimeMatchOperator.between
                  ? _timeUpper
                  : null,
            ),
      days: Set.unmodifiable(_days),
    );
  }

  Future<void> _submit() async {
    if (_saving) return;
    final fieldsValid = _form.currentState?.validate() ?? false;
    final timeValid = _timeError() == null;
    final amountInvalid = _amountError() != null;
    if (!fieldsValid || !timeValid || amountInvalid) {
      if (_recipientRows.any((row) => _recipientError(row) != null)) {
        _matches.expand();
        _recipientGroup.expand();
        return;
      }
      if (!timeValid || amountInvalid) _matches.expand();
      if (amountInvalid) {
        _amountGroup.expand();
      } else if (!timeValid) {
        _timeGroup.expand();
      }
      setState(() => _validateTime = true);
      return;
    }
    final limit = _parseAmount(_limit.text)!;
    final previous = widget.category;
    final name = normalizeCategoryName(_name.text);
    final cadenceChanged =
        previous != null && previous.budgetPeriod != _budgetPeriod;
    final category = CategoryDraft(
      name: name,
      icon: _icon,
      currency: _currency,
      budgetPeriod: _budgetPeriod,
      limit: limit,
      recipientPatterns: List.unmodifiable(_currentRecipients),
      matching: _buildMatching(),
    );
    if (widget.onSave case final save?) {
      if (cadenceChanged && !await _confirmBudgetPeriodChange(category)) return;
      if (!mounted) return;
      await _persist(() => save(category), savedPeriod: category.budgetPeriod);
    }
  }

  Future<bool> _confirmBudgetPeriodChange(CategoryDraft category) async {
    FocusScope.of(context).unfocus();
    final period = category.budgetPeriod;
    final amount = formatBudgetAmount(
      context,
      category.limit,
      category.currency,
      showCurrencyCode: true,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle:
          _transitionDuration == Duration.zero ||
              View.of(
                context,
              ).platformDispatcher.accessibilityFeatures.reduceMotion
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.tr('Cambiar período del presupuesto')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Nuevo límite: {amount}', {'amount': amount})),
            const SizedBox(height: 8),
            Text(
              context.tr(
                'El saldo se recalculará con los gastos ya asignados durante {period}.',
                {
                  'period': context.tr(
                    period == CategoryBudgetPeriod.monthly
                        ? 'el período mensual'
                        : 'el período anual',
                  ),
                },
              ),
            ),
          ],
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
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _confirmDelete() async {
    final delete = widget.onDelete;
    if (delete == null || _saving) return;
    final confirmed = await confirmDesignDeletion(
      context,
      title: context.tr('Eliminar categoría'),
      subject: widget.category!.name,
    );
    if (mounted && confirmed) await _persist(delete);
  }

  Future<void> _persist(
    Future<void> Function() action, {
    CategoryBudgetPeriod? savedPeriod,
  }) async {
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await action();
      if (mounted) Navigator.pop(context, savedPeriod);
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr(failure.message))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _RecipientRow {
  _RecipientRow([this.text = '', this.operator]) : existing = text.isNotEmpty;

  String text;
  RecipientPatternCode? operator;
  final bool existing;
}

String _amountLabel(BuildContext context, AmountMatchOperator operator) =>
    context.tr(switch (operator) {
      AmountMatchOperator.greaterThan => 'Mayor que',
      AmountMatchOperator.lessThan => 'Menor que',
      AmountMatchOperator.equal => 'Igual a',
      AmountMatchOperator.between => 'Entre',
    });

String _timeLabel(BuildContext context, TimeMatchOperator operator) =>
    context.tr(switch (operator) {
      TimeMatchOperator.after => 'Después de',
      TimeMatchOperator.before => 'Antes de',
      TimeMatchOperator.between => 'Entre',
    });
