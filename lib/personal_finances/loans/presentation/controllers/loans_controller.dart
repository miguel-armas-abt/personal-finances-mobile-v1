import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/repository/loan_repository.dart';

final loanRepositoryProvider = Provider<LoanRepository>(
  (ref) => LoanRepository(ref.watch(transportProvider)),
);

final loansProvider = FutureProvider.autoDispose<List<Loan>>((ref) async {
  ref.watch(movementRevisionProvider);
  final repository = ref.watch(loanRepositoryProvider);
  final currencies = await ref.watch(currenciesProvider.future);
  return repository.list(currencies);
});
