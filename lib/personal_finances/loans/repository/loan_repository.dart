import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/mapper/loan_mapper.dart';
import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';

class LoanRepository {
  LoanRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getLoanApi();

  final ApiTransport _transport;
  final LoanApi _api;

  Future<List<Loan>> list(List<CurrencyCode> currencies) =>
      _transport.run(() async {
        final response = await _api.listLoans(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('listLoans'),
        );
        return List.unmodifiable(
          requireValue(
            response.data,
            'loans',
          ).map((value) => mapLoan(value, currencies)),
        );
      });

  Future<void> create({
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
  }) => _transport.run(() async {
    final response = await _api.createLoan(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('createLoan'),
      loanCreate: toLoanCreate(
        side: side,
        counterparty: counterparty,
        currency: currency,
        principal: principal,
        interest: interest,
        dueDate: dueDate,
        date: date,
        transactionId: transactionId,
        requestId: requestId,
        comments: comments,
      ),
    );
    requireValue(response.data, 'new loan');
  });

  Future<Loan> updateTerms({
    required Loan loan,
    required DateTime dueDate,
    required int interest,
  }) => _runLoanMutation(() async {
    final response = await _api.updateLoan(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('updateLoan'),
      loanId: loan.id,
      loanUpdate: toLoanUpdate(
        loan: loan,
        dueDate: dueDate,
        interest: interest,
      ),
    );
    return mapLoan(requireValue(response.data, 'updated loan'), [
      loan.currency,
    ]);
  });

  Future<void> recordPayment({
    required Loan loan,
    required int amount,
    required DateTime date,
    required String requestId,
    String? transactionId,
    String? comments,
  }) => _runLoanMutation(() async {
    final response = await _api.recordLoanPayment(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('recordLoanPayment'),
      loanId: loan.id,
      loanPaymentCreate: toLoanPayment(
        loan: loan,
        amount: amount,
        date: date,
        transactionId: transactionId,
        requestId: requestId,
        comments: comments,
      ),
    );
    requireValue(response.data, 'loan payment');
  });

  Future<void> delete({
    required String loanId,
    required bool deleteMovements,
  }) => _runLoanMutation(() async {
    await _api.deleteLoan(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('deleteLoan'),
      loanId: loanId,
      deleteMovements: deleteMovements,
    );
  });

  Future<void> updatePayment({
    required Loan loan,
    required String paymentId,
    required String comments,
    int? amount,
    DateTime? date,
  }) => _runLoanMutation(() async {
    final response = await _api.updateLoanPayment(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('updateLoanPayment'),
      loanId: loan.id,
      transactionId: paymentId,
      loanPaymentUpdate: toLoanPaymentUpdate(
        loan: loan,
        amount: amount,
        date: date,
        comments: comments,
      ),
    );
    requireValue(response.data, 'updated loan payment');
  });

  Future<T> _runLoanMutation<T>(Future<T> Function() action) async {
    try {
      return await _transport.run(action);
    } on AppFailure catch (failure) {
      final code = switch (failure) {
        RemoteFailure(:final code) => code?.toString(),
        ValidationFailure(:final code) => code,
        _ => null,
      };
      final message = switch (code) {
        '5003' => 'El abono supera el saldo pendiente.',
        '5004' => 'La fecha del abono no puede ser anterior al préstamo.',
        '5008' => 'El monto y la fecha vienen del comprobante de Gmail.',
        '5005' => 'El préstamo ya está pagado.',
        '5006' =>
          'El monto total del préstamo no puede ser menor a lo abonado.',
        _ => null,
      };
      if (message == null) rethrow;
      throw ValidationFailure(message, code: code);
    }
  }
}
