import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_frequency.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/presentation/controllers/income_actions.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/movement_tile.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/unsaved_changes_guard.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/commons/logging/app_logger.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expense_actions.dart';

import 'package:uuid/uuid.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/controllers/loans_controller.dart';

class MovementFormPage extends ConsumerStatefulWidget {
  const MovementFormPage({
    this.expense,
    this.direction = CashFlowDirection.expense,
    this.asLoan = false,
    this.paymentLoan,
    super.key,
  }) : payment = null;

  MovementFormPage.loanPayment({
    required Loan loan,
    required LoanPayment this.payment,
    super.key,
  }) : expense = null,
       direction = loan.side.paymentDirection,
       asLoan = false,
       paymentLoan = loan;

  final Movement? expense;
  final CashFlowDirection direction;
  final bool asLoan;
  final Loan? paymentLoan;
  final LoanPayment? payment;

  @override
  ConsumerState<MovementFormPage> createState() => _MovementFormPageState();
}

class _MovementFormPageState extends ConsumerState<MovementFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _commentsController;
  final _counterparty = TextEditingController();
  final _interest = TextEditingController();
  final _loanRequestId = const Uuid().v4();
  late bool _asLoan = widget.asLoan;
  late Loan? _paymentLoan = widget.paymentLoan;
  bool _choosingLoan = false;
  DateTime? _dueDate;
  DateTime? _date;
  late final DateTime? _initialDate;
  late final ExpenseTimeZone _zone = ref.read(expenseTimeZoneProvider);
  late CurrencyCode _currency;
  late final CurrencyCode _initialCurrency;
  bool _currencyChosen = false;
  String? _selectedCategory;
  String? _selectedCategoryId;
  bool _isSubmitting = false;
  bool _isDeleting = false;
  late final CashFlowDirection _direction =
      widget.expense?.direction ?? widget.direction;
  Income? get _initialIncome => switch (widget.expense) {
    final Income income => income,
    _ => null,
  };
  Expense? get _initialExpense => switch (widget.expense) {
    final Expense expense => expense,
    _ => null,
  };

  late String _incomeType = _initialIncome?.type ?? 'OTHER';
  late IncomeFrequency _incomeFrequency =
      _initialIncome?.frequency ?? IncomeFrequency.oneTime;

  bool get _isIncome => _direction == CashFlowDirection.income;

  bool get _isBusy => _isSubmitting || _isDeleting || _choosingLoan;
  bool get _linked => widget.expense?.loanId != null;
  bool get _canConfigureLoan =>
      !_linked && !widget.asLoan && widget.paymentLoan == null;
  bool get _loanAction => _asLoan || _paymentLoan != null;
  bool get _ledgerLocked =>
      _linked ||
      (widget.payment != null
          ? widget.payment?.amountAndDateEditable != true
          : _isEditing && _loanAction);
  LoanSide get _loanSide => _isIncome ? LoanSide.payable : LoanSide.receivable;

  String get _title {
    if (widget.payment != null) {
      return _isIncome ? 'Editar ingreso' : 'Editar gasto';
    }
    if (_linked) return _isIncome ? 'Detalle de ingreso' : 'Detalle de gasto';
    if (!_isEditing && widget.paymentLoan != null) return 'Registrar abono';
    if (!_isEditing && widget.asLoan) return 'Nuevo préstamo';
    return _isIncome
        ? (_isEditing ? 'Editar ingreso' : 'Nuevo ingreso')
        : (_isEditing ? 'Editar gasto' : 'Nuevo gasto');
  }

  bool get _isEditing => widget.expense != null || widget.payment != null;
  String get _initialAmount {
    final payment = widget.payment;
    if (payment != null) {
      return formatMinorUnits(
        payment.amount,
        precision: _initialCurrency.decimalPrecision,
      );
    }
    final expense = widget.expense;
    return expense == null ? '' : formatMinorUnits(expense.money.amount);
  }

  String get _initialComments =>
      widget.payment?.comments ?? widget.expense?.comments ?? '';
  bool get _currencyNeedsSelection => !_currency.isKnown;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    final date =
        widget.payment?.date ??
        (expense == null ? DateTime.now() : expense.date);
    _initialDate = date == null ? null : _zone.wallTime(date);
    _date = _initialDate;
    _initialCurrency =
        widget.paymentLoan?.currency ??
        expense?.money.currency ??
        CurrencyCode.fromCode(ref.read(preferencesProvider).currency);
    _currency = _initialCurrency;
    _amountController = TextEditingController(text: _initialAmount);
    final category = _initialExpense?.category;
    _selectedCategory = category;
    _selectedCategoryId = _initialExpense?.categoryId;
    _commentsController = TextEditingController(text: _initialComments);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _commentsController.dispose();
    _counterparty.dispose();
    _interest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyState = ref.watch(currenciesProvider);
    final options = currencyState.asData?.value ?? const [];
    final selected =
        options.where((currency) => currency == _currency).firstOrNull ??
        _paymentLoan?.currency ??
        (_ledgerLocked && _currency.isKnown ? _currency : null);
    return UnsavedChangesGuard<bool>(
      hasChanges: _hasChanges,
      saving: _isBusy,
      child: DesignPage(
        title: context.tr(_title),
        actions: [
          if (widget.expense != null && !_linked)
            DesignDeleteButton(
              label: context.tr(
                _isDeleting
                    ? 'Eliminando…'
                    : (_isIncome ? 'Eliminar ingreso' : 'Eliminar gasto'),
              ),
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
                            onTap: _ledgerLocked ? null : _pickDate,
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
                            onTap: _date == null || _ledgerLocked
                                ? null
                                : _pickTime,
                          ),
                        ),
                      ],
                    ),
                    if (widget.expense?.recipient case final recipient?) ...[
                      const SizedBox(height: 11),
                      TextFormField(
                        initialValue: recipient,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: context.tr(
                            _isIncome ? 'Remitente' : 'Destinatario',
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 11),
                    if (_canConfigureLoan) ..._buildLoanActions(context),
                    if (_loanAction || _linked)
                      ..._buildLoanFields(context, selected ?? _currency)
                    else if (_isIncome)
                      ..._buildIncomeFields(context)
                    else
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
                      enabled: !_isBusy && !_linked,
                      decoration: InputDecoration(
                        labelText: context.tr('Comentario'),
                        hintText: _isEditing ? null : context.tr('Opcional'),
                      ),
                      maxLines: 3,
                      minLines: 1,
                      validator:
                          _isEditing && !_isIncome && !_loanAction && !_linked
                          ? _requiredText
                          : null,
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
              if (!_linked)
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
        enabled: !_isBusy && !_ledgerLocked,
        decoration: InputDecoration(
          labelText: context.tr('Monto'),
          hintText: _currencyNeedsSelection
              ? '0.00'
              : '${selected?.symbol ?? _currency.symbol} 0.00',
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: _linked
            ? null
            : (value) => _requiredPositiveAmount(
                value,
                (_isIncome ||
                        widget.payment != null ||
                        (_loanAction && !_isEditing))
                    ? selected?.decimalPrecision
                    : null,
              ),
      );

  Widget _buildCurrency(
    BuildContext context,
    List<CurrencyCode> options,
    CurrencyCode? selected,
  ) => FormField<CurrencyCode>(
    key: ValueKey((selected?.code, _currencyChosen)),
    initialValue: selected,
    validator: (value) =>
        value == null ? context.tr('Selecciona una moneda.') : null,
    builder: (field) => Semantics(
      label: context.tr('Moneda'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DesignOptionPicker<CurrencyCode>(
            title: context.tr('Moneda'),
            options: {for (final currency in options) currency: currency.code},
            value: selected,
            displayAsDefault: !_isEditing && !_currencyChosen,
            enabled:
                !_isBusy &&
                !_ledgerLocked &&
                _paymentLoan == null &&
                options.isNotEmpty,
            onSelected: (value) {
              if (value == null) return;
              field.didChange(value);
              setState(() {
                _currency = value;
                _currencyChosen = true;
              });
            },
          ),
          if (field.errorText case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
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

  List<Widget> _buildLoanActions(BuildContext context) {
    final hasPayment = _paymentLoan != null;
    final movement = widget.expense;
    final date = movement?.date;
    final loans = !_asLoan && !hasPayment && (movement == null || date != null)
        ? ref.watch(loansProvider).asData?.value ?? const <Loan>[]
        : const <Loan>[];
    final available = loans
        .where(
          (loan) =>
              !loan.isPaid &&
              loan.remaining > 0 &&
              loan.side.paymentDirection == _direction &&
              (movement == null ||
                  (loan.currency == movement.money.currency &&
                      date != null &&
                      !date.isBefore(loan.date))),
        )
        .toList();
    return [
      const SizedBox(height: 10),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          context.tr(_isIncome ? 'Recibir dinero prestado' : 'Prestar dinero'),
        ),
        value: _asLoan,
        onChanged: _isBusy || hasPayment
            ? null
            : (value) => setState(() => _asLoan = value),
      ),
      if (hasPayment || available.isNotEmpty)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(hasPayment ? Icons.link_off : Icons.link),
          title: Text(
            context.tr(
              hasPayment
                  ? 'Quitar vínculo'
                  : _isIncome
                  ? 'Vincular un abono recibido'
                  : 'Abonar a un préstamo recibido',
            ),
          ),
          onTap: _isBusy ? null : () => _chooseLoan(available),
        ),
    ];
  }

  List<Widget> _buildLoanFields(BuildContext context, CurrencyCode currency) {
    final payment = _paymentLoan;
    if (_linked) {
      return [
        ListTile(
          leading: const Icon(Icons.link),
          title: Text(context.tr('Movimiento vinculado a un préstamo')),
          subtitle: Text(
            context.tr(
              widget.expense?.loanMovement == LoanMovement.payment
                  ? 'Abono'
                  : 'Préstamo',
            ),
          ),
        ),
      ];
    }
    if (payment != null) {
      return [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.link),
          title: Text(payment.counterparty),
          subtitle: widget.payment?.amountAndDateEditable == false
              ? Text(context.tr('Importado desde Gmail'))
              : Text(
                  context.tr('Saldo pendiente: {amount}', {
                    'amount':
                        '${payment.currency.symbol} ${formatMinorUnits(payment.remaining, precision: payment.currency.decimalPrecision)}',
                  }),
                ),
        ),
      ];
    }
    return [
      TextFormField(
        controller: _counterparty,
        enabled: !_isBusy,
        textCapitalization: TextCapitalization.words,
        maxLength: 120,
        decoration: InputDecoration(
          labelText: context.tr(
            _isIncome ? 'Quién te prestó' : 'A quién le prestaste',
          ),
          counterText: '',
        ),
        validator: _requiredText,
      ),
      const SizedBox(height: 11),
      TextFormField(
        controller: _interest,
        enabled: !_isBusy,
        decoration: InputDecoration(
          labelText: context.tr('Interés total ({currency})', {
            'currency': currency.code,
          }),
          hintText: context.tr('Opcional'),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return null;
          final amount = tryParseMinorUnits(
            value.replaceAll(',', '.'),
            precision: currency.decimalPrecision,
          );
          return amount == null || amount < 0
              ? context.tr('Ingresa un interés válido.')
              : null;
        },
      ),
      const SizedBox(height: 11),
      _buildDateField(
        title: context.tr('Fecha de vencimiento'),
        value: _dueDate != null
            ? MaterialLocalizations.of(context).formatCompactDate(_dueDate!)
            : context.tr('Seleccionar fecha'),
        onTap: _pickDueDate,
      ),
    ];
  }

  Future<void> _pickDueDate() async {
    final date = _date ?? _zone.wallTime(DateTime.now());
    final first = DateTime(date.year, date.month, date.day);
    final current = _dueDate ?? first;
    final picked = await showDatePicker(
      context: context,
      currentDate: _zone.wallTime(DateTime.now()),
      initialDate: current.isBefore(first) ? first : current,
      firstDate: first,
      lastDate: DateTime(first.year + 30, 12, 31),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  Future<void> _chooseLoan(List<Loan> loans) async {
    if (_paymentLoan != null) {
      setState(() {
        _paymentLoan = null;
        _currency = _initialCurrency;
      });
      return;
    }
    setState(() => _choosingLoan = true);
    try {
      final available = {
        for (final loan in loans)
          loan:
              '${loan.counterparty} · ${loan.currency.code} ${formatMinorUnits(loan.remaining, precision: loan.currency.decimalPrecision)}',
      };
      final choice = await showDesignOptions<Loan>(
        context,
        title: context.tr(
          _isIncome
              ? '¿De qué préstamo recibiste el abono?'
              : '¿Qué préstamo estás abonando?',
        ),
        options: available,
        value: null,
      );
      if (!mounted || choice?.value == null) return;
      setState(() {
        _paymentLoan = choice!.value;
        _currency = _paymentLoan!.currency;
      });
    } on AppFailure catch (failure) {
      if (mounted) _showFailure(failure.message);
    } finally {
      if (mounted) setState(() => _choosingLoan = false);
    }
  }

  Future<void> _saveLoanMovement(DateTime instant) async {
    final existing = widget.expense;
    final payment = _paymentLoan;
    final currency =
        payment?.currency ??
        ref
            .read(currenciesProvider)
            .asData
            ?.value
            .where((currency) => currency == _currency)
            .firstOrNull ??
        _currency;
    final rawAmount = existing == null
        ? _amountController.text.replaceAll(',', '.')
        : formatMinorUnits(
            existing.money.amount,
            precision: existing.money.currency.decimalPrecision,
          );
    final amount = tryParseMinorUnits(
      rawAmount,
      precision: currency.decimalPrecision,
    );
    if (amount == null || amount <= 0) {
      throw const ValidationFailure('Ingresa un monto mayor a cero.');
    }
    final comments = _commentsController.text.trim();
    final repository = ref.read(loanRepositoryProvider);
    if (payment != null) {
      await repository.recordPayment(
        loan: payment,
        amount: amount,
        date: instant,
        requestId: _loanRequestId,
        transactionId: existing?.id,
        comments: comments,
      );
      return;
    }
    final dueDate = _dueDate!;
    await repository.create(
      side: _loanSide,
      counterparty: _counterparty.text.trim(),
      currency: currency,
      principal: amount,
      interest: _interest.text.trim().isEmpty
          ? 0
          : parseMinorUnits(
              _interest.text.replaceAll(',', '.'),
              precision: currency.decimalPrecision,
            ),
      dueDate: dueDate,
      date: instant,
      requestId: _loanRequestId,
      transactionId: existing?.id,
      comments: comments,
    );
  }

  List<Widget> _buildIncomeFields(BuildContext context) => [
    DesignOptionPicker<String>(
      title: context.tr('Tipo de ingreso'),
      showLabel: true,
      options: {
        'SALARY': context.tr('Salario'),
        'TRANSFER': context.tr('Transferencia recibida'),
        'FREELANCE': context.tr('Trabajo independiente'),
        'OTHER': context.tr('Otro ingreso'),
        if (!const {
          'SALARY',
          'TRANSFER',
          'FREELANCE',
          'OTHER',
        }.contains(_incomeType))
          _incomeType: context.tr(incomeTypeLabel(_incomeType)),
      },
      value: _incomeType,
      enabled: !_isBusy,
      onSelected: (type) {
        if (type != null) setState(() => _incomeType = type);
      },
    ),
    const SizedBox(height: 11),
    DesignOptionPicker<IncomeFrequency>(
      title: context.tr('Frecuencia'),
      showLabel: true,
      options: {
        IncomeFrequency.oneTime: context.tr('Una vez'),
        IncomeFrequency.weekly: context.tr('Semanal'),
        IncomeFrequency.biweekly: context.tr('Quincenal'),
        IncomeFrequency.monthly: context.tr('Mensual'),
        IncomeFrequency.yearly: context.tr('Anual'),
      },
      value: _incomeFrequency,
      enabled: !_isBusy,
      onSelected: (frequency) {
        if (frequency != null) setState(() => _incomeFrequency = frequency);
      },
    ),
  ];

  List<Widget> _buildCategory(BuildContext context) {
    final state = ref.watch(categoriesControllerProvider);
    final categories = {
      for (final category
          in state.value?.categories ?? const <ExpenseCategory>[])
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
    return _asLoan != widget.asLoan ||
        _paymentLoan?.id != widget.paymentLoan?.id ||
        _dueDate != null ||
        _counterparty.text.isNotEmpty ||
        _interest.text.isNotEmpty ||
        _amountController.text != _initialAmount ||
        (_selectedCategory ?? '') != (_initialExpense?.category ?? '') ||
        _selectedCategoryId != _initialExpense?.categoryId ||
        _commentsController.text != _initialComments ||
        _currency != _initialCurrency ||
        _date != _initialDate ||
        (_isIncome &&
            (_incomeType != (_initialIncome?.type ?? 'OTHER') ||
                _incomeFrequency !=
                    (_initialIncome?.frequency ?? IncomeFrequency.oneTime)));
  }

  Future<DateTime?> _showDatePicker() {
    final firstDate = DateTime.utc(2020);
    final lastDate = _zone
        .wallTime(DateTime.now())
        .add(const Duration(days: 365));
    final initial = _date ?? _zone.wallTime(DateTime.now());
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(firstDate) ? initial : firstDate,
      lastDate: initial.isAfter(lastDate) ? initial : lastDate,
      currentDate: _zone.wallTime(DateTime.now()),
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
      title: context.tr(_isIncome ? 'Eliminar ingreso' : 'Eliminar gasto'),
      subject: [
        expenseTitle(expense),
        expenseAmount(expense, Localizations.localeOf(context).toLanguageTag()),
      ].join(' · '),
    );
    if (!confirmed || !mounted || _isBusy) return;

    setState(() => _isDeleting = true);
    try {
      if (expense is Income) {
        await ref.read(incomeActionsProvider).delete(expense.id);
        if (mounted) Navigator.pop(context);
        return;
      }
      await ref.read(expenseActionsProvider).delete(expense.id);
      if (mounted) Navigator.pop(context);
    } on AppFailure catch (failure) {
      if (mounted) _showFailure(failure.message);
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _submit() async {
    if (_isBusy || _linked) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final date = _ledgerLocked ? _initialDate : _date;
    final originalInstant = widget.payment?.date ?? widget.expense?.date;
    final instant = date == null
        ? null
        : date == _initialDate && originalInstant != null
        ? originalInstant
        : _zone.instantFromWallTime(date);
    if (date != null && instant != null && _zone.wallTime(instant) != date) {
      _showFailure('Esa hora no existe en ese día. Elige otra hora.');
      return;
    }

    if (_loanAction && instant == null) {
      _showFailure('Selecciona una fecha.');
      return;
    }
    if (_asLoan && _dueDate == null) {
      _showFailure('Selecciona una fecha de vencimiento.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      if (widget.payment case final payment?) {
        await _updateLoanPayment(payment, instant!);
        if (mounted) {
          ref.read(movementRevisionProvider.notifier).increment();
          Navigator.pop(context, true);
        }
        return;
      }
      if (_loanAction) {
        await _saveLoanMovement(instant!);
        if (mounted) {
          ref.read(movementRevisionProvider.notifier).increment();
          Navigator.pop(context, true);
        }
        return;
      }
      if (_isIncome) {
        final currency =
            ref
                .read(currenciesProvider)
                .asData
                ?.value
                .where((item) => item == _currency)
                .firstOrNull ??
            _currency;
        await ref
            .read(incomeActionsProvider)
            .save(
              IncomeWriteRequest(
                date: instant,
                currency: currency,
                amount: parseMinorUnits(
                  _amountController.text.replaceAll(',', '.'),
                  precision: currency.decimalPrecision,
                ),
                source: widget.expense?.source ?? Movement.cashSourceCode,
                type: _incomeType,
                frequency: _incomeFrequency,
                comments: _commentsController.text,
              ),
              incomeId: _initialIncome?.id,
            );
        if (mounted) Navigator.pop(context, true);
        return;
      }
      final request = ExpenseWriteRequest(
        date: instant,
        currency: _currency,
        amount: parseMinorUnits(_amountController.text.replaceAll(',', '.')),
        source: widget.expense?.source ?? Movement.cashSourceCode,
        categoryId: _selectedCategoryId,
        comments: _commentsController.text,
      );

      await ref
          .read(expenseActionsProvider)
          .save(request, expenseId: widget.expense?.id);
      if (mounted) Navigator.pop(context, true);
    } on AppFailure catch (failure) {
      if (mounted) _showFailure(failure.message);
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
      _showFailure(
        _loanAction
            ? 'No se pudo guardar el préstamo o abono.'
            : 'No se pudo guardar el gasto.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _updateLoanPayment(LoanPayment payment, DateTime instant) {
    final loan = widget.paymentLoan!;
    return ref
        .read(loanRepositoryProvider)
        .updatePayment(
          loan: loan,
          paymentId: payment.id,
          comments: _commentsController.text.trim(),
          amount: payment.amountAndDateEditable
              ? parseMinorUnits(
                  _amountController.text.replaceAll(',', '.'),
                  precision: loan.currency.decimalPrecision,
                )
              : null,
          date: payment.amountAndDateEditable ? instant : null,
        );
  }

  void _showFailure(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr(message))));
  }

  String? _requiredPositiveAmount(String? value, int? precision) {
    final amount = tryParseMinorUnits(
      (value ?? '').replaceAll(',', '.'),
      precision: precision,
    );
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
