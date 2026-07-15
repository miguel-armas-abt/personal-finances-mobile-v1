import 'package:dio/dio.dart';
import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/backend_date_time_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/model/expense_csv_file.dart';

class ExpenseCsvRepository {
  ExpenseCsvRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getExpenseCSVApi();

  final ApiTransport _transport;
  final ExpenseCSVApi _api;

  Future<ExpenseCsvFile> export(ExpenseSearchCriteria criteria) =>
      _transport.run(() async {
        final response = await _api.exportCsv(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('exportCsv'),
          recipient: criteria.recipient,
          categoryId: criteria.categoryId,
          currency: criteria.currency,
          from: _serializeDate(criteria.from),
          to: _serializeDate(criteria.to),
        );
        final bytes = requireValue(response.data, 'CSV export');
        if (bytes.isEmpty) throw const FormatException('Empty CSV export');
        final disposition = response.headers.value('content-disposition');
        final name = disposition == null
            ? null
            : RegExp(
                r'filename="?([a-zA-Z0-9][a-zA-Z0-9._-]{0,120}\.csv)"?(?:;|$)',
                caseSensitive: false,
              ).firstMatch(disposition)?.group(1);
        return ExpenseCsvFile(name: name ?? 'expenses.csv', bytes: bytes);
      });

  Future<void> import(ExpenseCsvFile file) => _transport.run(() async {
    final response = await _transport.dio.post<void>(
      '/expenses/csv/import',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(
          file.bytes,
          filename: file.name,
          contentType: DioMediaType('text', 'csv'),
        ),
      }),
      options: Options(
        headers: {
          'Authorization': await _transport.authorization(),
          'caller-name': _transport.callerName,
          'trace-parent': _transport.trace(),
        },
        extra: _transport.operation('importCsv'),
      ),
    );
    if (response.statusCode != 201) {
      throw const FormatException('Unexpected CSV import status');
    }
  });

  String? _serializeDate(DateTime? value) =>
      value == null ? null : formatBackendUtcDateTime(value);
}
