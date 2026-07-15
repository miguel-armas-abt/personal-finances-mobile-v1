import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/model/expense_csv_file.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/presentation/controllers/expense_csv_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/widgets/profile_avatar.dart';

enum _Transfer { export, import }

enum _Period {
  month('Mes actual'),
  last30Days('Últimos 30 días'),
  last90Days('Últimos 90 días'),
  all('Todo el historial'),
  custom('Rango personalizado');

  const _Period(this.label);
  final String label;
}

class ExpenseCsvPage extends ConsumerStatefulWidget {
  const ExpenseCsvPage({super.key});

  @override
  ConsumerState<ExpenseCsvPage> createState() => _ExpenseCsvPageState();
}

class _ExpenseCsvPageState extends ConsumerState<ExpenseCsvPage> {
  final _recipient = TextEditingController();
  _Transfer _mode = _Transfer.export;
  _Period _period = _Period.month;
  DateTimeRange? _customRange;
  String? _categoryId;
  String? _currencyCode;
  ExpenseCsvFile? _file;
  String? _error;

  @override
  void dispose() {
    _recipient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final working = ref.watch(expenseCsvControllerProvider);
    final theme = Theme.of(context);

    return DesignPage(
      leadingAccessory: ProfileButton(
        onPressed: () => Navigator.maybePop(context),
      ),
      title: context.tr('Datos CSV'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          SegmentedButton<_Transfer>(
            segments: [
              ButtonSegment(
                value: _Transfer.export,
                icon: const Icon(Icons.download_outlined),
                label: Text(context.tr('Exportar')),
              ),
              ButtonSegment(
                value: _Transfer.import,
                icon: const Icon(Icons.upload_file_outlined),
                label: Text(context.tr('Importar')),
              ),
            ],
            showSelectedIcon: false,
            selected: {_mode},
            onSelectionChanged: working
                ? null
                : (selection) => setState(() {
                    _mode = selection.single;
                    _error = null;
                  }),
          ),
          const SizedBox(height: 24),
          if (_mode == _Transfer.export)
            ..._exportFields(working)
          else
            ..._importFields(working),
          if (_error case final error?) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                context.tr(error),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
          if (working) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(
              semanticsLabel: context.tr('Procesando CSV'),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: working
                ? null
                : switch (_mode) {
                    _Transfer.export => _export,
                    _Transfer.import => _file == null ? null : _import,
                  },
            icon: Icon(
              _mode == _Transfer.export
                  ? Icons.download_outlined
                  : Icons.upload_file_outlined,
            ),
            label: Text(
              context.tr(
                _mode == _Transfer.export ? 'Guardar CSV' : 'Importar CSV',
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _exportFields(bool working) {
    final categories = ref.watch(categoriesControllerProvider);
    final currencies = ref.watch(currenciesProvider);
    final selectedRange = _customRange;
    return [
      DropdownButtonFormField<_Period>(
        initialValue: _period,
        isExpanded: true,
        decoration: InputDecoration(labelText: context.tr('Período')),
        items: [
          for (final period in _Period.values)
            DropdownMenuItem(
              value: period,
              child: Text(context.tr(period.label)),
            ),
        ],
        onChanged: working
            ? null
            : (period) {
                if (period != null) setState(() => _period = period);
              },
      ),
      if (_period == _Period.custom) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: working ? null : _chooseRange,
          icon: const Icon(Icons.date_range_outlined),
          label: Text(
            selectedRange == null
                ? context.tr('Elegir fechas')
                : _rangeLabel(selectedRange),
          ),
        ),
      ],
      const SizedBox(height: 16),
      TextField(
        controller: _recipient,
        enabled: !working,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: context.tr('Destinatario'),
          hintText: context.tr('Opcional'),
        ),
      ),
      const SizedBox(height: 16),
      _filter(
        label: context.tr('Categoría'),
        allLabel: context.tr('Todas las categorías'),
        options: categories.whenData(
          (items) => {
            for (final category in items) ?category.id: category.name,
          },
        ),
        selected: _categoryId,
        onChanged: working
            ? null
            : (value) => setState(() => _categoryId = value),
        retry: () => ref.invalidate(categoriesControllerProvider),
      ),
      const SizedBox(height: 16),
      _filter(
        label: context.tr('Moneda'),
        allLabel: context.tr('Todas las monedas'),
        options: currencies.whenData(
          (items) => {
            for (final currency in items) currency.code: currency.code,
          },
        ),
        selected: _currencyCode,
        onChanged: working
            ? null
            : (value) => setState(() => _currencyCode = value),
        retry: () => ref.invalidate(currenciesProvider),
      ),
    ];
  }

  Widget _filter({
    required String label,
    required String allLabel,
    required AsyncValue<Map<String, String>> options,
    required String? selected,
    required ValueChanged<String?>? onChanged,
    required VoidCallback retry,
  }) {
    final entries = {
      ...?options.value,
      if (selected != null && options.value?.containsKey(selected) != true)
        selected: selected,
    };
    return DropdownButtonFormField<String>(
      key: ValueKey((label, selected)),
      initialValue: selected ?? '',
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: options.hasError
            ? IconButton(
                tooltip: context.tr('Reintentar'),
                onPressed: onChanged == null ? null : retry,
                icon: const Icon(Icons.refresh),
              )
            : null,
      ),
      items: [
        DropdownMenuItem(value: '', child: Text(allLabel)),
        for (final entry in entries.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged == null || entries.isEmpty
          ? null
          : (value) => onChanged(value == '' ? null : value),
    );
  }

  List<Widget> _importFields(bool working) {
    final theme = Theme.of(context);
    final file = _file;
    return [
      Text(
        context.tr(
          'Los gastos del archivo se añadirán a tu cuenta. Conserva los encabezados del CSV exportado.',
        ),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      if (file != null)
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(file.name),
            trailing: IconButton(
              tooltip: context.tr('Quitar archivo'),
              onPressed: working
                  ? null
                  : () => setState(() {
                      _file = null;
                      _error = null;
                    }),
              icon: const Icon(Icons.close),
            ),
          ),
        ),
      OutlinedButton.icon(
        onPressed: working ? null : _chooseFile,
        icon: const Icon(Icons.folder_open_outlined),
        label: Text(
          context.tr(
            file == null ? 'Seleccionar archivo CSV' : 'Cambiar archivo',
          ),
        ),
      ),
    ];
  }

  Future<void> _chooseRange() async {
    final today = _today();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(today.year + 1, 12, 31),
      currentDate: today,
      initialDateRange: _customRange,
      helpText: context.tr('Filtrar gastos por fechas'),
    );
    if (!mounted || range == null) return;
    setState(() {
      _customRange = range;
      _error = null;
    });
  }

  String _rangeLabel(DateTimeRange range) {
    final format = MaterialLocalizations.of(context).formatCompactDate;
    return '${format(range.start)} – ${format(range.end)}';
  }

  DateTime _today() => DateUtils.dateOnly(limaWallTime(DateTime.now()));

  DateTimeRange? _range() {
    final today = _today();
    final (start, end) = switch (_period) {
      _Period.month => (
        DateTime(today.year, today.month),
        DateTime(today.year, today.month + 1, 0),
      ),
      _Period.last30Days => (
        DateTime(today.year, today.month, today.day - 29),
        today,
      ),
      _Period.last90Days => (
        DateTime(today.year, today.month, today.day - 89),
        today,
      ),
      _Period.custom => (_customRange?.start, _customRange?.end),
      _Period.all => (null, null),
    };
    if (start == null || end == null) return null;
    return DateTimeRange(start: start, end: end);
  }

  Future<void> _export() async {
    final range = _range();
    if (_period == _Period.custom && range == null) {
      setState(() => _error = 'Elige las fechas para exportar.');
      return;
    }
    final recipient = _recipient.text.trim();
    final end = range?.end;
    final criteria = ExpenseSearchCriteria(
      recipient: recipient.isEmpty ? null : recipient,
      categoryId: _categoryId,
      currency: _currencyCode,
      from: range == null ? null : limaInstantFromWallTime(range.start),
      to: end == null
          ? null
          : limaInstantFromWallTime(
              DateTime(end.year, end.month, end.day, 23, 59, 59),
            ),
    );
    FocusScope.of(context).unfocus();
    await _perform(() async {
      final saved = await ref
          .read(expenseCsvControllerProvider.notifier)
          .export(criteria, isActive: () => mounted);
      if (mounted && saved == true) _showSuccess('CSV guardado.');
    }, 'No se pudo guardar el CSV.');
  }

  Future<void> _chooseFile() => _perform(() async {
    final file = await ref
        .read(expenseCsvControllerProvider.notifier)
        .chooseFile();
    if (mounted && file != null) setState(() => _file = file);
  }, 'No se pudo abrir el archivo CSV.');

  Future<void> _import() async {
    final file = _file;
    if (file == null) return;
    await _perform(() async {
      final imported = await ref
          .read(expenseCsvControllerProvider.notifier)
          .import(file);
      if (!mounted || imported != true) return;
      setState(() => _file = null);
      _showSuccess('Gastos importados.');
    }, 'No se pudo importar el CSV.');
  }

  Future<void> _perform(Future<void> Function() action, String fallback) async {
    setState(() => _error = null);
    try {
      await action();
    } on CancelledFailure {
      return;
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = switch (failure) {
          ValidationFailure(status: 400 || 422)
              when _mode == _Transfer.import =>
            'Revisa los encabezados y los datos del CSV.',
          _ => failure.message,
        };
      });
    } on Exception {
      if (mounted) setState(() => _error = fallback);
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr(message))));
  }
}
