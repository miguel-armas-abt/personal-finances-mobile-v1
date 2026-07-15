import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:personal_finances_mobile_v1/app/settings/repository/personal_finances_settings_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/persistence/secure_token_storage.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository_impl.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_search_criteria.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_repository_impl.dart';

void main() {
  late ApiTransport transport;
  late ExpenseRepositoryImpl repository;
  late _Adapter adapter;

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
    adapter = _Adapter();
    transport.dio.httpClientAdapter = adapter;
    repository = ExpenseRepositoryImpl(transport);
  });

  tearDown(() => transport.dio.close());

  test('settings decodes the assignment and initial sync periods', () async {
    adapter.body =
        '{"expenses":{"categories":{"assignmentLookbackDays":120},"sync":{"initialCheckpointLookbackDays":360}}}';

    final settings = await PersonalFinancesSettingsRepository(
      transport,
    ).getExpenseLookbacks();

    expect(settings, (
      assignmentLookbackDays: 120,
      initialCheckpointLookbackDays: 360,
    ));
    expect(adapter.request.method, 'GET');
    expect(adapter.request.uri.path, endsWith('/personal-finances/settings'));
  });

  test('category assignment sends only the overwrite preference', () async {
    adapter.status = 204;
    final categories = CategoryRepositoryImpl(transport);
    final updated = await categories.assignExisting(
      overwriteExistingCategories: true,
    );

    expect(updated, 0);
    expect(adapter.request.method, 'POST');
    expect(
      adapter.request.uri.path,
      '/poc/personal-finances/v1/expenses/categories/assignment',
    );
    expect(jsonDecode(adapter.request.data as String), {
      'overwriteExistingCategories': true,
    });
  });
  test(
    'given the configured period, assignment leaves the cutoff to the server',
    () async {
      adapter.status = 204;
      final categories = CategoryRepositoryImpl(transport);
      await categories.assignExisting(overwriteExistingCategories: false);
      expect(jsonDecode(adapter.request.data as String), {
        'overwriteExistingCategories': false,
      });
    },
  );

  test(
    'category listing decodes a root array, including an empty list',
    () async {
      final categories = CategoryRepositoryImpl(transport);
      adapter.body = '[]';
      expect(await categories.findAll(), isEmpty);
      adapter.body =
          '[{"id":"507f1f77bcf86cd799439001","name":"OCIO","currency":{"code":"PEN","symbol":"S/"},"limit":{"amount":"50","balance":"50","isExceeded":false}}]';
      expect((await categories.findAll()).single.name, 'OCIO');
      expect(adapter.request.uri.path, endsWith('/expenses/categories'));
    },
  );

  test(
    'category writes address a single category and never send the catalog',
    () async {
      const id = '507f1f77bcf86cd799439000';
      const item = ExpenseCategory(
        name: 'Caf\u00e9',
        currency: CurrencyCode.pen,
        limit: CategoryLimit(amount: 5000, isExceeded: false, balance: 5000),
        recipientPatterns: [],
      );
      adapter.body =
          '{"id":"$id","name":"CAF\u00c9","currency":{"code":"PEN","symbol":"S/"},"limit":{"amount":"50","balance":"50","isExceeded":false}}';
      final categories = CategoryRepositoryImpl(transport);

      adapter.status = 201;
      final created = await categories.create(item);
      expect(created.id, id);
      expect(adapter.request.method, 'POST');
      expect(adapter.request.uri.path, endsWith('/expenses/categories'));
      expect(jsonDecode(adapter.request.data as String), {
        'name': item.name,
        'currency': 'PEN',
        'limit': '50.00',
        'recipientPatterns': [],
      });

      adapter.status = 200;
      final updated = await categories.update(
        id,
        item,
        updateExistingExpenses: true,
      );
      expect(updated.id, id);
      expect(adapter.request.method, 'PUT');
      expect(adapter.request.uri.path, endsWith('/expenses/categories/$id'));
      expect(jsonDecode(adapter.request.data as String), {
        'name': item.name,
        'currency': 'PEN',
        'limit': '50.00',
        'recipientPatterns': [],
        'updateExistingExpenses': true,
      });

      adapter.status = 204;
      await categories.delete(id);
      expect(adapter.request.method, 'DELETE');
      expect(adapter.request.uri.path, endsWith('/expenses/categories/$id'));
      expect(adapter.request.data, isNull);
    },
  );

  test(
    'given a search when sent then the generated client follows the contract',
    () async {
      adapter.body =
          '{"expenses":[{"id":"one","date":"2026-06-30T13:44:00Z","currency":{"code":"PEN"},"amount":"0.29","detail":{"category":"Caf\u00e9","categoryId":"507f1f77bcf86cd799439000","source":{"code":"CASH","shortDescription":"CASH"}}}],"nextCursor":"opaque+cursor"}';
      final result = await repository.search(
        criteria: ExpenseSearchCriteria(
          from: DateTime.utc(2026, 6, 30, 13, 44),
          categoryId: '507f1f77bcf86cd799439000',
        ),
        encodedCursor: 'previous+cursor',
      );

      expect(adapter.request.uri.path, '/poc/personal-finances/v1/expenses');
      expect(
        adapter.request.uri.queryParameters['from'],
        '2026-06-30T13:44:00Z',
      );
      expect(
        adapter.request.uri.queryParameters['encodedCursor'],
        'previous+cursor',
      );
      expect(adapter.request.headers['Authorization'], 'Bearer test-token');
      expect(adapter.request.headers['caller-name'], 'mobile-test');
      expect(adapter.request.headers['trace-parent'], isA<String>());
      expect(result.expenses.single.money.amount, 29);
      expect(result.expenses.single.source, 'CASH');
      expect(result.expenses.single.sourceShortDescription, 'CASH');
      expect(
        adapter.request.uri.queryParameters['categoryId'],
        '507f1f77bcf86cd799439000',
      );
      expect(result.expenses.single.categoryId, '507f1f77bcf86cd799439000');
      expect(result.expenses.single.category, 'Caf\u00e9');
      expect(result.nextCursor, 'opaque+cursor');
    },
  );

  test(
    'given a mixed page when decoded then valid expenses and the cursor are retained',
    () async {
      adapter.body = '''
        {
          "expenses": [
            {
              "id": "expense-a",
              "date": "2026-11-25T20:58:23Z",
              "detail": {"recipient": "Comercio de prueba", "source": {"code": "BCP_DEBIT_CARD", "shortDescription": "YAPE"}},
              "currency": {"code": "PEN", "symbol": "S/"},
              "amount": "3.89"
            },
            {"id": "expense-without-details"},
            {
              "id": "expense-unknown-currency",
              "date": "2026-11-25T20:58:23Z",
              "detail": {"source": {"code": "MANUAL", "shortDescription": "MANUAL"}},
              "currency": {"code": "UNKNOWN"},
              "amount": "12.00"
            }
          ],
          "nextCursor": "next-page"
        }
      ''';

      final page = await repository.search(
        criteria: const ExpenseSearchCriteria(),
      );

      expect(page.expenses.map((expense) => expense.id), [
        'expense-a',
        'expense-unknown-currency',
      ]);
      expect(page.expenses.first.money.amount, 389);
      expect(page.expenses[1].money.currency.code, 'UNKNOWN');
      expect(page.omittedCount, 1);
      expect(page.nextCursor, 'next-page');
    },
  );
  test(
    'given missing expense fields when decoded then the repository fails',
    () async {
      adapter.body = '{"expenses":[{"id":"one"}]}';
      await expectLater(
        repository.search(criteria: const ExpenseSearchCriteria()),
        throwsA(isA<DecodingFailure>()),
      );
    },
  );

  test(
    'given a no-content sync when decoded then it returns an empty result',
    () async {
      adapter.status = 204;
      expect(await repository.sync('test-gmail-token'), isEmpty);
      expect(adapter.request.headers['gmail-access-token'], 'test-gmail-token');
    },
  );
}

class _Adapter implements HttpClientAdapter {
  late RequestOptions request;
  int status = 200;
  String body = '';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
