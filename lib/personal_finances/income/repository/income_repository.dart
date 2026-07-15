import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_write_request.dart';

abstract interface class IncomeRepository {
  Future<String> create(IncomeWriteRequest request);

  Future<void> update({
    required String incomeId,
    required IncomeWriteRequest request,
  });

  Future<void> delete(String incomeId);
}
