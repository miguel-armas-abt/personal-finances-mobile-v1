import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/unsaved_changes_guard.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/controllers/loans_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';

class LoanTermsPage extends ConsumerStatefulWidget {
  const LoanTermsPage({required this.loan, super.key});

  final Loan loan;

  @override
  ConsumerState<LoanTermsPage> createState() => _LoanTermsPageState();
}

class _LoanTermsPageState extends ConsumerState<LoanTermsPage> {
  final _form = GlobalKey<FormState>();
  late DateTime _dueDate = DateUtils.dateOnly(widget.loan.dueDate);
  late final TextEditingController _interest = TextEditingController(
    text: formatMinorUnits(widget.loan.interest, precision: _precision),
  );
  bool _saving = false;
  String? _error;

  int get _precision => widget.loan.currency.decimalPrecision;

  @override
  void dispose() {
    _interest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final zone = ref.watch(expenseTimeZoneProvider);
    return UnsavedChangesGuard<void>(
      hasChanges:
          !DateUtils.isSameDay(_dueDate, widget.loan.dueDate) ||
          _parseInterest() != widget.loan.interest,
      saving: _saving,
      child: DesignPage(
        title: context.tr('Editar préstamo'),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.tr('Fecha de vencimiento')),
                      subtitle: Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatCompactDate(_dueDate),
                      ),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: _saving
                          ? null
                          : () async {
                              final first = DateUtils.dateOnly(
                                zone.wallTime(widget.loan.date),
                              );
                              final selected = await showDatePicker(
                                context: context,
                                initialDate: _dueDate.isBefore(first)
                                    ? first
                                    : _dueDate,
                                currentDate: zone.wallTime(DateTime.now()),
                                firstDate: first,
                                lastDate: DateTime(
                                  _dueDate.year > first.year + 30
                                      ? _dueDate.year
                                      : first.year + 30,
                                  12,
                                  31,
                                ),
                              );
                              if (selected != null && mounted) {
                                setState(() {
                                  _dueDate = selected;
                                  _error = null;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _interest,
                      enabled: !_saving,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.tr('Interés total ({currency})', {
                          'currency': widget.loan.currency.code,
                        }),
                      ),
                      validator: (_) {
                        final amount = _parseInterest();
                        return amount == null || amount < 0
                            ? context.tr('Ingresa un interés válido.')
                            : null;
                      },
                      onChanged: (_) => setState(() => _error = null),
                    ),
                    if (_error case final error?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            context.tr(error),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            DesignConfirmButton(
              label: context.tr(_saving ? 'Guardando…' : 'Guardar'),
              inProgress: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  int? _parseInterest() => tryParseMinorUnits(
    _interest.text.trim().replaceAll(',', '.'),
    precision: _precision,
  );

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    final interest = _parseInterest();
    if (interest == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(loanRepositoryProvider)
          .updateTerms(
            loan: widget.loan,
            dueDate: _dueDate,
            interest: interest,
          );
      if (!mounted) return;
      ref.read(movementRevisionProvider.notifier).increment();
      Navigator.of(context).pop();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
