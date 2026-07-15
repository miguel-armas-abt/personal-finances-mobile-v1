import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/expense_tile.dart';
import 'package:personal_finances_mobile_v1/commons/logging/app_logger.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expenses_controller.dart';

class ExpenseFormPage extends ConsumerStatefulWidget {
  const ExpenseFormPage({this.expense, super.key});

  final Expense? expense;

  @override
  ConsumerState<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends ConsumerState<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _recipientController;
  late final TextEditingController _commentsController;
  DateTime? _date;
  late final DateTime? _initialDate;
  late CurrencyCode _currency;
  late final CurrencyCode _initialCurrency;
  bool _currencyChosen = false;
  String? _selectedCategory;
  String? _selectedCategoryId;
  bool _isSubmitting = false;
  bool _isDeleting = false;

  bool get _isBusy => _isSubmitting || _isDeleting;

  bool get _isEditing => widget.expense != null;
  bool get _currencyNeedsSelection => !_currency.isKnown;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    final date = expense == null ? DateTime.now() : expense.date;
    _initialDate = date == null ? null : limaWallTime(date);
    _date = _initialDate;
    _initialCurrency =
        expense?.money.currency ??
        CurrencyCode.fromCode(ref.read(preferencesProvider).currency);
    _currency = _initialCurrency;
    _amountController = TextEditingController(
      text: expense == null ? '' : formatMinorUnits(expense.money.amount),
    );
    _recipientController = TextEditingController(
      text: expense?.recipient ?? '',
    );
    final category = expense?.category;
    _selectedCategory = category;
    _selectedCategoryId = expense?.categoryId;
    _commentsController = TextEditingController(text: expense?.comments ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _recipientController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyState = ref.watch(currenciesProvider);
    final options = currencyState.asData?.value ?? const [];
    final selected = options
        .where((currency) => currency == _currency)
        .firstOrNull;
    return PopScope<bool>(
      canPop: !_isBusy && !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _isBusy) return;
        final discard = await confirmDesignAction(
          context,
          title: context.tr('Descartar cambios'),
          message: context.tr('Se perderán los datos que aún no guardaste.'),
          action: context.tr('Descartar cambios'),
        );
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: DesignPage(
        title: _isEditing
            ? context.tr('Editar gasto')
            : context.tr('Nuevo gasto'),
        actions: [
          if (_isEditing)
            DesignDeleteButton(
              label: context.tr(_isDeleting ? 'Eliminando…' : 'Eliminar gasto'),
              onPressed: _isBusy ? null : _delete,
            ),
        ],
        child: Form(
          key: _formKey,
          onChanged: () => setState(() {}),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                  children: [
                    if (_currencyNeedsSelection) ...[
                      Text(
                        context.tr(
                          'Completa el monto y selecciona la moneda correcta',
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final currencyWidth =
                            (52 +
                                    MediaQuery.textScalerOf(context).scale(16) *
                                        3)
                                .clamp(0.0, constraints.maxWidth * .48)
                                .toDouble();
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildAmount(context, selected)),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: currencyWidth,
                              child: _buildCurrency(context, options, selected),
                            ),
                          ],
                        );
                      },
                    ),
                    if (currencyState.isLoading)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(context.tr('Cargando monedas…')),
                      ),
                    if (currencyState.hasError)
                      TextButton(
                        onPressed: () => ref.invalidate(currenciesProvider),
                        child: Text(context.tr('Reintentar')),
                      ),
                    const SizedBox(height: 11),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDateField(
                            title: context.tr('Fecha'),
                            value: _date == null
                                ? context.tr('Sin definir')
                                : MaterialLocalizations.of(
                                    context,
                                  ).formatCompactDate(_date!),
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildDateField(
                            title: context.tr('Hora'),
                            value: _date == null
                                ? context.tr('Sin definir')
                                : TimeOfDay.fromDateTime(
                                    _date!,
                                  ).format(context),
                            onTap: _date == null ? null : _pickTime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    TextFormField(
                      controller: _recipientController,
                      enabled: !_isBusy,
                      decoration: InputDecoration(
                        labelText: context.tr('Destinatario'),
                        hintText: context.tr('Ej. Mercado Central'),
                      ),
                    ),
                    const SizedBox(height: 11),
                    ..._buildCategory(context),
                    const SizedBox(height: 11),
                    TextFormField(
                      controller: _commentsController,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      hintLocales: [
                        if (Localizations.localeOf(context).languageCode !=
                            'es')
                          Localizations.localeOf(context),
                        const Locale('es', 'PE'),
                      ],
                      enabled: !_isBusy,
                      decoration: InputDecoration(
                        labelText: context.tr('Comentario'),
                        hintText: _isEditing ? null : context.tr('Opcional'),
                      ),
                      maxLines: 3,
                      minLines: 1,
                      validator: _isEditing ? _requiredText : null,
                    ),
                    if (widget.expense case final expense?) ...[
                      const SizedBox(height: 12),
                      Text(
                        expenseSourceLabel(context, expense),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              DesignConfirmButton(
                label: context.tr(_isSubmitting ? 'Guardando…' : 'Guardar'),
                inProgress: _isSubmitting,
                onPressed: _isBusy ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmount(BuildContext context, CurrencyCode? selected) =>
      TextFormField(
        controller: _amountController,
        enabled: !_isBusy,
        decoration: InputDecoration(
          labelText: context.tr('Monto'),
          hintText: _currencyNeedsSelection
              ? '0.00'
              : '${selected?.symbol ?? _currency.symbol} 0.00',
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: _requiredPositiveAmount,
      );

  Widget _buildCurrency(
    BuildContext context,
    List<CurrencyCode> options,
    CurrencyCode? selected,
  ) => Semantics(
    label: context.tr('Moneda'),
    child: DropdownButtonFormField<CurrencyCode>(
      key: ValueKey((selected?.code, _currencyChosen)),
      initialValue: _isEditing || _currencyChosen ? selected : null,
      isExpanded: true,
      icon: const Icon(Icons.arrow_drop_down),
      decoration: const InputDecoration(
        errorMaxLines: 3,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 18),
      ),
      hint: DesignDropdownPlaceholder(
        selected?.code ?? context.tr('Sin definir'),
      ),
      items: [
        for (final currency in options)
          DropdownMenuItem(
            value: currency,
            child: Text(currency.code, overflow: TextOverflow.ellipsis),
          ),
      ],
      validator: (_) =>
          selected == null ? context.tr('Selecciona una moneda.') : null,
      onChanged: _isBusy
          ? null
          : (value) {
              if (value != null) {
                setState(() {
                  _currency = value;
                  _currencyChosen = true;
                });
              }
            },
    ),
  );

  Widget _buildDateField({
    required String title,
    required String value,
    required VoidCallback? onTap,
  }) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      title: Text(title),
      subtitle: Text(value),
      onTap: _isBusy ? null : onTap,
    ),
  );

  List<Widget> _buildCategory(BuildContext context) {
    final state = ref.watch(categoriesControllerProvider);
    final categories = {
      for (final category in state.value ?? const <ExpenseCategory>[])
        ?category.id: category,
    };
    return [
      FormField<String>(
        initialValue: _selectedCategory,
        validator: _isEditing ? (_) => _requiredText(_selectedCategory) : null,
        builder: (field) {
          final title = context.tr('Categoría');
          final helper = state.isLoading
              ? context.tr('Cargando categorías…')
              : state.hasError
              ? context.tr('No pudimos cargar tus categorías')
              : categories.isEmpty
              ? context.tr('Aún no tienes categorías')
              : null;
          final theme = Theme.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, bottom: 4),
                child: Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: field.hasError
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              InputDecorator(
                decoration: InputDecoration(
                  helperText: helper,
                  errorText: field.errorText,
                  border: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                child: DesignOptionPicker<String>(
                  key: const ValueKey('expense category picker'),
                  title: title,
                  options: {
                    if (!_isEditing) null: context.tr('Sin definir'),
                    for (final entry in categories.entries)
                      entry.key: entry.value.name,
                  },
                  value:
                      _selectedCategoryId ??
                      (_selectedCategory == null ? null : ''),
                  fallback: _selectedCategory,
                  enabled: !_isBusy && categories.isNotEmpty,
                  onSelected: (value) {
                    final category = categories[value];
                    field.didChange(category?.name);
                    setState(() {
                      _selectedCategory = category?.name;
                      _selectedCategoryId = category?.id;
                    });
                  },
                ),
              ),
            ],
          );
        },
      ),
      if (state.hasError)
        TextButton(
          onPressed: _isBusy
              ? null
              : () => ref.invalidate(categoriesControllerProvider),
          child: Text(context.tr('Reintentar')),
        ),
    ];
  }

  bool get _hasChanges {
    final expense = widget.expense;
    return _amountController.text !=
            (expense == null ? '' : formatMinorUnits(expense.money.amount)) ||
        _recipientController.text != (expense?.recipient ?? '') ||
        (_selectedCategory ?? '') != (expense?.category ?? '') ||
        _selectedCategoryId != expense?.categoryId ||
        _commentsController.text != (expense?.comments ?? '') ||
        _currency != _initialCurrency ||
        _date != _initialDate;
  }

  Future<DateTime?> _showDatePicker() {
    final firstDate = DateTime.utc(2020);
    final lastDate = limaWallTime(
      DateTime.now(),
    ).add(const Duration(days: 365));
    final initial = _date ?? limaWallTime(DateTime.now());
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(firstDate) ? initial : firstDate,
      lastDate: initial.isAfter(lastDate) ? initial : lastDate,
      currentDate: limaWallTime(DateTime.now()),
    );
  }

  Future<TimeOfDay?> _showTimePicker() => showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(_date!),
  );

  Future<void> _pickDate() async {
    final picked = await _showDatePicker();
    if (picked == null || !mounted) return;
    setState(
      () => _date = DateTime.utc(
        picked.year,
        picked.month,
        picked.day,
        _date?.hour ?? 0,
        _date?.minute ?? 0,
        _date?.second ?? 0,
        _date?.millisecond ?? 0,
        _date?.microsecond ?? 0,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await _showTimePicker();
    if (picked == null || !mounted) return;
    setState(
      () => _date = DateTime.utc(
        _date!.year,
        _date!.month,
        _date!.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  Future<void> _delete() async {
    if (_isBusy) return;
    final expense = widget.expense!;
    final confirmed = await confirmDesignDeletion(
      context,
      title: context.tr('Eliminar gasto'),
      subject: [
        expenseTitle(expense),
        expenseAmount(expense, Localizations.localeOf(context).toLanguageTag()),
      ].join(' · '),
    );
    if (!confirmed || !mounted || _isBusy) return;

    setState(() => _isDeleting = true);
    try {
      final deleted = await ref
          .read(expensesControllerProvider.notifier)
          .delete(expense.id);
      if (!mounted) return;
      if (deleted) {
        Navigator.pop(context);
        return;
      }
      _showFailure(
        ref.read(expensesControllerProvider).message ??
            'No se pudo eliminar el gasto.',
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _submit() async {
    if (_isBusy) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      final request = ExpenseWriteRequest(
        date: _date == null ? null : limaInstantFromWallTime(_date!),
        currency: _currency,
        amount: parseMinorUnits(_amountController.text.replaceAll(',', '.')),
        source: widget.expense?.source ?? Expense.cashSourceCode,
        recipient: _recipientController.text,
        categoryId: _selectedCategoryId,
        comments: _commentsController.text,
      );

      final controller = ref.read(expensesControllerProvider.notifier);
      final saved = _isEditing
          ? await controller.update(
              expenseId: widget.expense!.id,
              request: request,
            )
          : await controller.create(request);

      if (!mounted) {
        return;
      }
      if (saved) {
        Navigator.pop(context, true);
        return;
      }

      final message = ref.read(expensesControllerProvider).message;
      _showFailure(message ?? 'No se pudo guardar el gasto.');
    } on Object catch (error, stackTrace) {
      AppLogger.error(
        'Expense submit failed',
        name: 'app.expenses',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      _showFailure('No se pudo guardar el gasto.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showFailure(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr(message))));
  }

  String? _requiredPositiveAmount(String? value) {
    final amount = tryParseMinorUnits((value ?? '').replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      return context.tr('Ingresa un monto mayor a cero.');
    }
    return null;
  }

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.tr('Campo requerido.');
    }
    return null;
  }
}
