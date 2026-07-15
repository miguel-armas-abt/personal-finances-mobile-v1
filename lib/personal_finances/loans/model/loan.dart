import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

enum LoanSide {
  receivable(CashFlowDirection.expense, CashFlowDirection.income),
  payable(CashFlowDirection.income, CashFlowDirection.expense);

  const LoanSide(this.principalDirection, this.paymentDirection);
  final CashFlowDirection principalDirection;
  final CashFlowDirection paymentDirection;
}

class Loan {
  const Loan({
    required this.id,
    required this.side,
    required this.counterparty,
    required this.currency,
    required this.principal,
    required this.interest,
    required this.dueDate,
    required this.date,
    required this.paid,
    required this.remaining,
    required this.isPaid,
    required this.overdue,
    required this.payments,
    this.comments,
  });

  final String id;
  final LoanSide side;
  final String counterparty;
  final CurrencyCode currency;
  final int principal;
  final int interest;
  final DateTime dueDate;
  final DateTime date;
  final int paid;
  final int remaining;
  final bool isPaid;
  final bool overdue;
  final List<LoanPayment> payments;
  final String? comments;
}

class LoanPayment {
  const LoanPayment({
    required this.id,
    required this.amount,
    required this.date,
    required this.amountAndDateEditable,
    this.comments,
  });
  final String id;
  final int amount;
  final DateTime date;
  final bool amountAndDateEditable;
  final String? comments;
}
