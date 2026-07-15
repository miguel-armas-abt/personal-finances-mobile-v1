import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/movement_amount_format.dart';

String loanStatusLabel(BuildContext context, Loan loan) {
  if (loan.isPaid) return context.tr('Pagado');
  if (loan.overdue) return context.tr('Vencido');
  return context.tr('Pendiente');
}

String formatLoanAmount(BuildContext context, Loan loan, int minorUnits) =>
    formatMovementAmount(
      formatMinorUnits(minorUnits, precision: loan.currency.decimalPrecision),
      loan.currency.symbol,
      Localizations.localeOf(context).toLanguageTag(),
    );
