import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/controllers/loans_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/loan_display.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/pages/loan_terms_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_form_page.dart';

class LoanDetailPage extends ConsumerStatefulWidget {
  const LoanDetailPage({required this.loan, super.key});

  final Loan loan;

  @override
  ConsumerState<LoanDetailPage> createState() => _LoanDetailPageState();
}

class _LoanDetailPageState extends ConsumerState<LoanDetailPage> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loansProvider);
    final loan = state.value
        ?.where((item) => item.id == widget.loan.id)
        .firstOrNull;
    final current = loan ?? widget.loan;
    final isMissing = state.hasValue && loan == null;
    final canEdit =
        !state.isLoading && !state.hasError && !_deleting && !isMissing;
    final zone = ref.watch(expenseTimeZoneProvider);
    final dates = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final payments = [...current.payments]
      ..sort((a, b) => b.date.compareTo(a.date));
    return PopScope(
      canPop: !_deleting,
      child: DesignPage(
        title: context.tr('Detalle del préstamo'),
        actions: [
          if (!current.isPaid && !isMissing)
            IconButton(
              tooltip: context.tr('Editar préstamo'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: !canEdit
                  ? null
                  : () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => LoanTermsPage(loan: current),
                      ),
                    ),
            ),
          if (!isMissing)
            DesignDeleteButton(
              label: context.tr(
                _deleting ? 'Eliminando…' : 'Eliminar préstamo',
              ),
              onPressed: canEdit ? () => _delete(current) : null,
            ),
        ],
        child: isMissing
            ? Center(
                child: Text(context.tr('El préstamo ya no está disponible.')),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  if (_deleting || state.isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(),
                    ),
                  if (state.hasError)
                    TextButton.icon(
                      onPressed: () => ref.invalidate(loansProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text(context.tr('Reintentar')),
                    ),
                  _LoanOverview(loan: current),
                  const SizedBox(height: 12),
                  _LoanFacts(loan: current),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            context.tr('Abonos'),
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ),
                      if (!current.isPaid)
                        FloatingActionButton.extended(
                          heroTag: null,
                          tooltip: context.tr('Registrar abono'),
                          icon: const Icon(Icons.add),
                          label: Text(context.tr('Abono')),
                          onPressed: !canEdit
                              ? null
                              : () => _openMovement(
                                  MovementFormPage(
                                    direction: current.side.paymentDirection,
                                    paymentLoan: current,
                                  ),
                                ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (payments.isEmpty)
                    Text(
                      context.tr('Sin abonos aún'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  for (final payment in payments)
                    Card(
                      key: ValueKey(payment.id),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(
                          formatLoanAmount(context, current, payment.amount),
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          [
                            dates.formatCompactDate(
                              zone.wallTime(payment.date),
                            ),
                            if (payment.comments case final comments?
                                when comments.trim().isNotEmpty)
                              comments,
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: !canEdit
                            ? null
                            : () => _openMovement(
                                MovementFormPage.loanPayment(
                                  loan: current,
                                  payment: payment,
                                ),
                              ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _openMovement(MovementFormPage page) => Navigator.of(
    context,
  ).push<bool>(MaterialPageRoute<bool>(builder: (_) => page));

  Future<void> _delete(Loan loan) async {
    if (_deleting) return;
    final deleteMovements = await showDialog<bool>(
      context: context,
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => const _DeleteLoanDialog(),
    );
    if (!mounted || deleteMovements == null || _deleting) return;
    setState(() => _deleting = true);
    try {
      await ref
          .read(loanRepositoryProvider)
          .delete(loanId: loan.id, deleteMovements: deleteMovements);
      if (!mounted) return;
      ref.read(movementRevisionProvider.notifier).increment();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              deleteMovements
                  ? 'Préstamo y movimientos eliminados'
                  : 'Préstamo eliminado',
            ),
          ),
        ),
      );
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr(failure.message))));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }
}

class _LoanOverview extends StatelessWidget {
  const _LoanOverview({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sideLabel = context.tr(
      loan.side == LoanSide.receivable ? 'Por cobrar' : 'Por pagar',
    );
    final status = loanStatusLabel(context, loan);
    return DesignSummaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                sideLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: DesignSummaryCard.foreground,
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppTheme.calendarMonthSelectionFill,
                  borderRadius: AppTheme.controlRadius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    status,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: DesignSummaryCard.foreground,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            loan.counterparty,
            style: theme.textTheme.titleMedium?.copyWith(
              color: DesignSummaryCard.foreground,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('Saldo pendiente'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: DesignSummaryCard.foreground,
            ),
          ),
          Text(
            formatLoanAmount(context, loan, loan.remaining),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanFacts extends StatelessWidget {
  const _LoanFacts({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    final comments = loan.comments?.trim();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LoanFact(
              label: context.tr('Fecha de vencimiento'),
              value: dates.formatCompactDate(loan.dueDate),
            ),
            _LoanFact(
              label: context.tr('Monto inicial'),
              value: formatLoanAmount(context, loan, loan.principal),
            ),
            if (loan.interest > 0)
              _LoanFact(
                label: context.tr('Interés'),
                value: formatLoanAmount(context, loan, loan.interest),
              ),
            _LoanFact(
              label: context.tr('Pagado'),
              value: formatLoanAmount(context, loan, loan.paid),
            ),
            if (comments != null && comments.isNotEmpty) ...[
              const Divider(height: 16),
              Text(comments),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoanFact extends StatelessWidget {
  const _LoanFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteLoanDialog extends StatefulWidget {
  const _DeleteLoanDialog();

  @override
  State<_DeleteLoanDialog> createState() => _DeleteLoanDialogState();
}

class _DeleteLoanDialogState extends State<_DeleteLoanDialog> {
  bool _deleteMovements = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      scrollable: true,
      shape: const RoundedRectangleBorder(borderRadius: AppTheme.cardRadius),
      title: Text(context.tr('¿Eliminar préstamo?')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('El préstamo desaparecerá de tu lista.')),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Eliminar también sus movimientos')),
            subtitle: Text(
              context.tr(
                _deleteMovements
                    ? 'Se eliminarán el movimiento inicial y todos los abonos.'
                    : 'El movimiento inicial y los abonos seguirán en el calendario.',
              ),
            ),
            value: _deleteMovements,
            onChanged: (value) =>
                setState(() => _deleteMovements = value ?? false),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Cancelar')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.pop(context, _deleteMovements),
          child: Text(context.tr('Eliminar')),
        ),
      ],
    );
  }
}
