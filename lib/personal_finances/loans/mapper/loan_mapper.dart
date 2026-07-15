import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/utils/backend_date_time_format.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';

LoanCreate toLoanCreate({
  required LoanSide side,
  required String counterparty,
  required CurrencyCode currency,
  required int principal,
  required int interest,
  required DateTime dueDate,
  required DateTime date,
  required String requestId,
  String? transactionId,
  String? comments,
}) => LoanCreate(
  direction: side == LoanSide.receivable
      ? LoanDirection.RECEIVABLE
      : LoanDirection.PAYABLE,
  counterparty: counterparty,
  currency: currency.code,
  principal: formatMinorUnits(principal, precision: currency.decimalPrecision),
  interest: formatMinorUnits(interest, precision: currency.decimalPrecision),
  dueDate: _formatDueDate(dueDate),
  date: formatBackendUtcDateTime(date),
  transactionId: transactionId,
  requestId: requestId,
  comments: comments,
);

LoanUpdate toLoanUpdate({
  required Loan loan,
  required DateTime dueDate,
  required int interest,
}) => LoanUpdate(
  dueDate: _formatDueDate(dueDate),
  interest: formatMinorUnits(
    interest,
    precision: loan.currency.decimalPrecision,
  ),
);

String _formatDueDate(DateTime date) => DateTime(
  date.year,
  date.month,
  date.day,
).toIso8601String().split('T').first;

LoanPaymentCreate toLoanPayment({
  required Loan loan,
  required int amount,
  required DateTime date,
  required String requestId,
  String? transactionId,
  String? comments,
}) => LoanPaymentCreate(
  amount: formatMinorUnits(amount, precision: loan.currency.decimalPrecision),
  date: formatBackendUtcDateTime(date),
  transactionId: transactionId,
  requestId: requestId,
  comments: comments,
);

LoanPaymentUpdate toLoanPaymentUpdate({
  required Loan loan,
  required String comments,
  int? amount,
  DateTime? date,
}) => LoanPaymentUpdate(
  amount: amount == null
      ? null
      : formatMinorUnits(amount, precision: loan.currency.decimalPrecision),
  date: date == null ? null : formatBackendUtcDateTime(date),
  comments: comments,
);

Loan mapLoan(LoanResponse row, List<CurrencyCode> currencies) {
  final wireAmounts = [
    row.principal,
    row.interest,
    row.paid,
    row.remaining,
    ...row.payments.map((payment) => payment.amount),
  ];
  final observedPrecision = wireAmounts.fold(0, (precision, amount) {
    final parts = amount.split('.');
    final digits = parts.length == 2 ? parts.last.length : 0;
    return digits > precision ? digits : precision;
  });
  if (observedPrecision > 4) {
    throw const FormatException('Invalid loan amount');
  }
  final currency =
      currencies.where((item) => item.code == row.currency).firstOrNull ??
      CurrencyCode(
        row.currency,
        row.currency,
        decimalPrecision: observedPrecision,
      );
  int parse(String value) =>
      parseMinorUnits(value, precision: currency.decimalPrecision);
  return Loan(
    id: row.id,
    side: row.direction == LoanDirection.RECEIVABLE
        ? LoanSide.receivable
        : LoanSide.payable,
    counterparty: row.counterparty,
    currency: currency,
    principal: parse(row.principal),
    interest: parse(row.interest),
    dueDate: DateTime.parse('${row.dueDate}T00:00:00Z'),
    date: DateTime.parse(row.date).toUtc(),
    paid: parse(row.paid),
    remaining: parse(row.remaining),
    isPaid: row.status == LoanStatus.PAID,
    overdue: row.overdue,
    comments: row.comments,
    payments: List.unmodifiable(
      row.payments.map(
        (payment) => LoanPayment(
          id: payment.transactionId,
          amount: parse(payment.amount),
          date: DateTime.parse(payment.date).toUtc(),
          comments: payment.comments,
          amountAndDateEditable: payment.amountAndDateEditable == true,
        ),
      ),
    ),
  );
}
