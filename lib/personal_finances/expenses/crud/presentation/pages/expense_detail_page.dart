import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/utils/lima_date_time.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expenses_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/expense_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/expense_card_transition.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/expense_tile.dart';

class ExpenseDetailTile extends StatelessWidget {
  const ExpenseDetailTile({required this.expense, this.index = 0, super.key});

  final Expense expense;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpenseCardTransition(
      closedColor: theme.cardTheme.color ?? theme.colorScheme.surface,
      closedBuilder: (context, open) =>
          ExpenseTile(expense: expense, index: index, onOpen: open),
      pageBuilder: (context) => ExpenseDetailPage(expense: expense),
    );
  }
}

class ExpenseDetailPage extends ConsumerStatefulWidget {
  const ExpenseDetailPage({required this.expense, super.key});

  final Expense expense;

  @override
  ConsumerState<ExpenseDetailPage> createState() => _ExpenseDetailPageState();
}

class _ExpenseDetailPageState extends ConsumerState<ExpenseDetailPage> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final expense = widget.expense;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = DateFormat(
      'd MMM yyyy · HH:mm',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(limaWallTime(expense.date));

    return DesignPage(
      title: context.tr('Detalle del gasto'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
        children: [
          Text(date),
          const SizedBox(height: 24),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppTheme.navy,
              borderRadius: AppTheme.cardRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expenseTitle(expense),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    expenseAmount(
                      expense,
                      Localizations.localeOf(context).toLanguageTag(),
                    ),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 36,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    [
                      expense.category ?? context.tr('Sin categoría'),
                      expense.money.currency.code,
                    ].join(' · '),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!expense.money.currency.isKnown) ...[
            const SizedBox(height: 16),
            DesignNotice(
              title: context.tr('Moneda sin identificar'),
              message: context.tr(
                'Edita el gasto para seleccionar la moneda correcta.',
              ),
              color: AppTheme.sand,
              ink: AppTheme.amber,
            ),
          ],
          const SizedBox(height: 32),
          Card(
            child: ListTile(
              title: Text(context.tr('Origen')),
              subtitle: Text(expense.sourceShortDescription ?? expense.source),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              title: Text(context.tr('Comentario')),
              subtitle: Text(expense.comments ?? context.tr('Sin comentario')),
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _deleting ? null : _edit,
            child: Text(
              expense.money.currency.isKnown
                  ? context.tr('Editar gasto')
                  : context.tr('Completar gasto'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: colors.errorContainer,
              foregroundColor: colors.onErrorContainer,
            ),
            onPressed: _deleting ? null : _delete,
            child: Text(
              _deleting
                  ? context.tr('Eliminando…')
                  : context.tr('Eliminar gasto'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseFormPage(expense: widget.expense),
      ),
    );
    if (saved == true && mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final expense = widget.expense;
    final confirmed = await confirmDesignAction(
      context,
      title: context.tr('Eliminar gasto'),
      message:
          '${expenseTitle(expense)} · ${expenseAmount(expense, Localizations.localeOf(context).toLanguageTag())}\n${context.tr('Se retirará de tus movimientos.')}',
      action: context.tr('Eliminar gasto'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    try {
      final deleted = await ref
          .read(expensesControllerProvider.notifier)
          .delete(expense.id);
      if (deleted && mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }
}
