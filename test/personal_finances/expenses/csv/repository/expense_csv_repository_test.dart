import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/persistence/secure_token_storage.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/model/expense_csv_file.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/repository/expense_csv_repository.dart';

void main() {
  late ApiTransport transport;
  late ExpenseCsvRepository repository;
  late _CsvAdapter adapter;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'access_token': 'test-token'});
    transport = ApiTransport(
      const AppConfig(
        apiBaseUrl: 'https://example.invalid/poc/personal-finances/v1',
        callerName: 'mobile-test',
        googleClientId: null,
        googleWebClientId: null,
      ),
      TokenStorage(const FlutterSecureStorage()),
    );
    adapter = _CsvAdapter();
    transport.dio.httpClientAdapter = adapter;
    repository = ExpenseCsvRepository(transport);
  });

  tearDown(() => transport.dio.close());

  test(
    'given export filters when requested then the client sends the CSV contract',
    () async {
      final file = await repository.export(
        ExpenseSearchCriteria(
          recipient: 'Caf\u00e9',
          categoryId: '507f1f77bcf86cd799439001',
          currency: 'PEN',
          from: DateTime.utc(2026, 6, 1, 5),
          to: DateTime.utc(2026, 7, 1, 4, 59, 59),
        ),
      );

      expect(adapter.request.method, 'GET');
      expect(
        adapter.request.uri.path,
        '/poc/personal-finances/v1/expenses/csv/export',
      );
      expect(adapter.request.uri.queryParameters, {
        'recipient': 'Caf\u00e9',
        'categoryId': '507f1f77bcf86cd799439001',
        'currency': 'PEN',
        'from': '2026-06-01T05:00:00Z',
        'to': '2026-07-01T04:59:59Z',
      });
      expect(adapter.request.headers['Authorization'], 'Bearer test-token');
      expect(adapter.request.headers['caller-name'], 'mobile-test');
      expect(file.name, 'expenses-25-05-2026.csv');
      expect(utf8.decode(file.bytes), _CsvAdapter.csv);
    },
  );

  test(
    'given export without filters when the filename is unsafe then only a local default is used',
    () async {
      adapter.disposition = 'attachment; filename="../expenses.csv"';
      final file = await repository.export(const ExpenseSearchCriteria());

      expect(adapter.request.uri.queryParameters, isEmpty);
      expect(file.name, 'expenses.csv');
    },
  );

  test(
    'given a CSV when imported then the client submits a file part and accepts 201',
    () async {
      await repository.import(
        ExpenseCsvFile(
          name: 'example.csv',
          bytes: Uint8List.fromList(utf8.encode(_CsvAdapter.csv)),
        ),
      );

      expect(adapter.request.method, 'POST');
      expect(
        adapter.request.uri.path,
        '/poc/personal-finances/v1/expenses/csv/import',
      );
      expect(adapter.request.headers['Authorization'], 'Bearer test-token');
      expect(adapter.request.headers['caller-name'], 'mobile-test');
      expect(adapter.request.headers['trace-parent'], isA<String>());
      final form = adapter.request.data as FormData;
      expect(form.fields, isEmpty);
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'example.csv');
      expect(form.files.single.value.contentType.toString(), 'text/csv');
      expect(adapter.upload, contains(_CsvAdapter.csv));
    },
  );
}

class _CsvAdapter implements HttpClientAdapter {
  static const csv = 'date,recipient\n2026-06-15,Caf\u00e9\n';

  late RequestOptions request;
  String disposition = 'attachment; filename="expenses-25-05-2026.csv"';
  String? upload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (options.method == 'POST') {
      upload = await utf8.decoder.bind(requestStream!).join();
      return ResponseBody.fromString('', 201);
    }
    return ResponseBody.fromString(
      csv,
      200,
      headers: {
        'content-disposition': [disposition],
        Headers.contentTypeHeader: ['text/csv; charset=UTF-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
