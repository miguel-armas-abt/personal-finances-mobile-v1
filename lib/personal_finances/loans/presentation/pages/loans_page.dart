import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_view_selector.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/loan_display.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/pages/loan_detail_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/controllers/loans_controller.dart';

class LoansPage extends ConsumerStatefulWidget {
  const LoansPage({required this.headerLeading, super.key});

  final Widget headerLeading;

  @override
  ConsumerState<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends ConsumerState<LoansPage> {
  LoanSide _selected = LoanSide.receivable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loans = ref.watch(loansProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignGradientHeader(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                widget.headerLeading,
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr('Préstamos'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  color: Colors.white,
                  tooltip: context.tr('Nuevo préstamo'),
                  onPressed: () => Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => MovementFormPage(
                        direction: _selected.principalDirection,
                        asLoan: true,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: DesignViewSelector<LoanSide>(
            options: {
              LoanSide.receivable: context.tr('Por cobrar'),
              LoanSide.payable: context.tr('Por pagar'),
            },
            selected: _selected,
            onSelected: (side) => setState(() => _selected = side),
          ),
        ),
        Expanded(
          child: loans.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr('No pudimos cargar tus préstamos')),
                  TextButton(
                    onPressed: () => ref.invalidate(loansProvider),
                    child: Text(context.tr('Reintentar')),
                  ),
                ],
              ),
            ),
            data: (loans) {
              final visible =
                  loans.where((loan) => loan.side == _selected).toList()
                    ..sort((a, b) {
                      if (a.isPaid != b.isPaid) return a.isPaid ? 1 : -1;
                      return a.dueDate.compareTo(b.dueDate);
                    });
              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(loansProvider);
                  await ref
                      .read(loansProvider.future)
                      .then<void>((_) {}, onError: (Object _) {});
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: visible.isEmpty ? 1 : visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    if (visible.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            context.tr(
                              _selected == LoanSide.receivable
                                  ? 'Aún no tienes préstamos por cobrar'
                                  : 'Aún no tienes préstamos por pagar',
                            ),
                          ),
                        ),
                      );
                    }
                    final loan = visible[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          loan.isPaid
                              ? Icons.task_alt
                              : loan.side == LoanSide.receivable
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                        ),
                        title: Text(
                          loan.counterparty,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          [
                            loanStatusLabel(context, loan),
                            if (!loan.isPaid)
                              formatLoanAmount(context, loan, loan.remaining),
                          ].join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => LoanDetailPage(loan: loan),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
