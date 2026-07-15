import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/repository/expense_analysis_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_frequency.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/repository/income_repository_impl.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_repository.dart';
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
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/repository/loan_repository.dart';

void main() {
  late ApiTransport transport;
  late MovementRepository repository;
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
    repository = MovementRepository(transport);
  });

  tearDown(() => transport.dio.close());

  test('loan due dates preserve calendar days in both directions', () async {
    const currency = CurrencyCode('PEN', 'Soles');
    adapter.body = jsonEncode({
      'id': 'loan-1',
      'principalTransactionId': 'transaction-1',
      'direction': 'RECEIVABLE',
      'counterparty': 'Ana',
      'currency': 'PEN',
      'principal': '100.25',
      'interest': '2.50',
      'dueDate': '2027-01-05',
      'date': '2026-12-31T22:00:00Z',
      'paid': '0.00',
      'overdue': false,
      'remaining': '102.75',
      'status': 'OPEN',
      'payments': <Map<String, Object>>[],
    });
    final loans = LoanRepository(transport);
    await loans.create(
      side: LoanSide.receivable,
      counterparty: 'Ana',
      currency: currency,
      principal: 10025,
      interest: 250,
      dueDate: DateTime(2027, 1, 5),
      date: DateTime.utc(2026, 12, 31, 22),
      requestId: 'request-1',
    );
    final request = jsonDecode(adapter.request.data as String) as Map;
    expect(request['dueDate'], '2027-01-05');
    expect(request['principal'], '100.25');
    expect(request['interest'], '2.50');

    adapter.body = '[${adapter.body}]';
    final result = await loans.list([currency]);
    expect(result.single.dueDate, DateTime.utc(2027, 1, 5));
    expect(result.single.remaining, 10275);
    adapter.body = jsonEncode({
      ...jsonDecode(adapter.body).first as Map<String, dynamic>,
      'dueDate': '2027-02-05',
      'interest': '10.75',
      'remaining': '111.00',
    });
    final updated = await loans.updateTerms(
      loan: result.single,
      dueDate: DateTime(2027, 2, 5),
      interest: 1075,
    );
    expect(adapter.request.method, 'PUT');
    expect(adapter.request.uri.path, endsWith('/loans/loan-1'));
    expect(jsonDecode(adapter.request.data as String), {
      'dueDate': '2027-02-05',
      'interest': '10.75',
    });
    expect(updated.remaining, 11100);

    adapter.status = 409;
    adapter.body = '{"code":"5003"}';
    await expectLater(
      loans.recordPayment(
        loan: updated,
        amount: 11101,
        date: DateTime.utc(2027, 1, 1),
        requestId: 'payment-1',
      ),
      throwsA(
        isA<ValidationFailure>().having(
          (failure) => failure.message,
          'message',
          'El abono supera el saldo pendiente.',
        ),
      ),
    );
  });

  test(
    'when editing payment comments, bank amount and date stay omitted',
    () async {
      final loans = LoanRepository(transport);
      const loanId = '507f1f77bcf86cd799439011';
      const paymentId = '507f1f77bcf86cd799439012';
      final loan = Loan(
        id: loanId,
        side: LoanSide.receivable,
        counterparty: 'Ana',
        currency: CurrencyCode.pen,
        principal: 10000,
        interest: 0,
        dueDate: DateTime.utc(2027, 1, 7),
        date: DateTime.utc(2027),
        paid: 1000,
        remaining: 9000,
        isPaid: false,
        overdue: false,
        payments: const [],
      );
      adapter.body = jsonEncode({
        'id': loanId,
        'principalTransactionId': '507f1f77bcf86cd799439013',
        'direction': 'RECEIVABLE',
        'counterparty': 'Ana',
        'currency': 'PEN',
        'principal': '100.00',
        'interest': '0.00',
        'dueDate': '2027-01-07',
        'date': '2027-01-01T00:00:00Z',
        'paid': '10.00',
        'remaining': '90.00',
        'overdue': false,
        'status': 'OPEN',
        'payments': [
          {
            'transactionId': paymentId,
            'amount': '10.00',
            'date': '2027-01-02T00:00:00Z',
            'amountAndDateEditable': false,
          },
        ],
      });

      await loans.updatePayment(loan: loan, paymentId: paymentId, comments: '');
      expect(adapter.request.method, 'PATCH');
      expect(
        adapter.request.uri.path,
        endsWith('/loans/$loanId/payments/$paymentId'),
      );
      expect(jsonDecode(adapter.request.data as String), {'comments': ''});
    },
  );

  test(
    'when deleting a loan, the associated movement choice is explicit',
    () async {
      final loans = LoanRepository(transport);
      adapter.status = 204;
      adapter.body = '';
      for (final deleteMovements in [false, true]) {
        await loans.delete(loanId: 'loan-1', deleteMovements: deleteMovements);
        expect(adapter.request.method, 'DELETE');
        expect(adapter.request.uri.path, endsWith('/loans/loan-1'));
        expect(
          adapter.request.uri.queryParameters,
          containsPair('deleteMovements', deleteMovements.toString()),
        );
      }
    },
  );

  test(
    'when recording income the dedicated endpoints carry its cadence',
    () async {
      const incomeId = '507f1f77bcf86cd799439010';
      final incomes = IncomeRepositoryImpl(transport);
      final request = IncomeWriteRequest(
        date: DateTime.utc(2026, 12, 27, 23),
        currency: CurrencyCode.pen,
        amount: 125050,
        source: 'CASH',
        comments: 'Pago quincenal',
        type: 'SALARY',
        frequency: IncomeFrequency.biweekly,
      );

      adapter.body = jsonEncode({'incomeId': incomeId});
      adapter.status = 201;
      expect(await incomes.create(request), incomeId);
      expect(adapter.request.method, 'POST');
      expect(adapter.request.uri.path, endsWith('/incomes'));
      final body = jsonDecode(adapter.request.data as String) as Map;
      expect(body['incomeCadence'], 'FORTNIGHTLY');
      expect(body['incomeType'], 'SALARY');
      expect(body['amount'], '1250.50');
      expect(body['detail'], {'source': 'CASH', 'comments': 'Pago quincenal'});
      expect(body.containsKey('direction'), isFalse);

      adapter.status = 204;
      adapter.body = '';
      await incomes.update(incomeId: incomeId, request: request);
      expect(adapter.request.method, 'PUT');
      expect(adapter.request.uri.path, endsWith('/incomes/$incomeId'));
      await incomes.delete(incomeId);
      expect(adapter.request.method, 'DELETE');
      expect(adapter.request.uri.path, endsWith('/incomes/$incomeId'));
    },
  );

  test(
    'when reading a mixed calendar each direction becomes its own model',
    () async {
      final row = {
        'id': 'expense-id',
        'direction': 'EXPENSE',
        'date': '2026-12-27T23:00:00Z',
        'currency': {'code': 'PEN'},
        'amount': '19.50',
        'detail': {
          'source': {'code': 'CASH', 'shortDescription': 'Manual'},
        },
      };
      adapter.body = jsonEncode({
        'movements': [
          row,
          {
            ...row,
            'id': 'income-id',
            'direction': 'INCOME',
            'incomeType': 'SALARY',
            'incomeCadence': 'MONTHLY',
          },
        ],
        'nextCursor': 'next',
      });
      final result = await MovementRepository(transport).searchMovements(
        from: DateTime.utc(2026, 12, 1),
        to: DateTime.utc(2026, 12, 31),
        includeUndated: true,
      );
      expect(adapter.request.uri.path, endsWith('/movements'));
      expect(adapter.request.uri.queryParameters['direction'], 'ALL');
      expect(result.items.first, isA<Expense>());
      expect(
        result.items.last,
        isA<Income>().having(
          (item) => item.frequency,
          'frequency',
          IncomeFrequency.monthly,
        ),
      );
      expect(result.nextCursor, 'next');
    },
  );

  test('settings decodes the category assignment period', () async {
    adapter.body =
        '{"expenses":{"categories":{"assignmentLookbackDays":120},"sync":{"initialCheckpointLookbackDays":360}}}';

    final settings = await PersonalFinancesSettingsRepository(
      transport,
    ).getAssignmentLookbackDays();

    expect(settings, 120);
    expect(adapter.request.method, 'GET');
    expect(adapter.request.uri.path, endsWith('/personal-finances/settings'));
  });

  test(
    'account preferences use independent fields and patch only the selected value',
    () async {
      final settings = PersonalFinancesSettingsRepository(transport);
      adapter.body =
          '{"timeZone":"America/New_York","currency":"PEN","language":"es"}';
      final preferences = await settings.getUserPreferences();
      expect(preferences.timeZone, 'America/New_York');
      expect(preferences.currency, 'PEN');
      expect(preferences.language, 'es');
      expect(adapter.request.method, 'GET');
      expect(
        adapter.request.uri.path,
        endsWith('/personal-finances/preferences'),
      );

      adapter.body =
          '{"timeZone":"Asia/Tokyo","currency":"PEN","language":"es"}';
      final updated = await settings.updateUserPreferences(
        timeZone: 'Asia/Tokyo',
      );
      expect(updated.timeZone, 'Asia/Tokyo');
      expect(adapter.request.method, 'PATCH');
      expect(
        adapter.request.uri.path,
        endsWith('/personal-finances/preferences'),
      );
      expect(jsonDecode(adapter.request.data as String), {
        'timeZone': 'Asia/Tokyo',
      });
    },
  );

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
    'budget snapshot decodes the totals and progress reported by the backend',
    () async {
      final categories = CategoryRepositoryImpl(transport);
      adapter.body = '{"categories":[],"totals":[]}';
      expect((await categories.loadBudget()).categories, isEmpty);
      adapter.body =
          '{"categories":[{"id":"507f1f77bcf86cd799439001","name":"OCIO","budgetPeriod":"MONTHLY","currency":{"code":"PEN","symbol":"S/"},"limit":{"amount":"50","balance":"50","isExceeded":false,"usageRatio":0.3}}],"totals":[{"budgetPeriod":"MONTHLY","currency":{"code":"PEN","symbol":"S/"},"amount":"57.10"}]}';
      final snapshot = await categories.loadBudget();
      expect(snapshot.categories.single.name, 'OCIO');
      expect(snapshot.categories.single.limit.usageRatio, .3);
      expect(snapshot.totals.single.amount, 5710);
      expect(
        adapter.request.uri.path,
        endsWith('/expenses/categories/budget-summary'),
      );
    },
  );

  test(
    'category writes address a single category and never send the catalog',
    () async {
      const id = '507f1f77bcf86cd799439000';
      const item = CategoryDraft(
        name: 'Caf\u00e9',
        currency: CurrencyCode.pen,
        budgetPeriod: CategoryBudgetPeriod.monthly,
        limit: 5000,
        recipientPatterns: [],
      );
      adapter.body =
          '{"id":"$id","name":"CAF\u00c9","currency":{"code":"PEN","symbol":"S/"},"limit":{"amount":"50","balance":"50","isExceeded":false,"usageRatio":0},"budgetPeriod":"MONTHLY"}';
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
        'budgetPeriod': 'MONTHLY',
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
        'icon': {},
        'currency': 'PEN',
        'limit': '50.00',
        'budgetPeriod': 'MONTHLY',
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
          '{"movements":[{"id":"one","direction":"EXPENSE","date":"2026-06-30T13:44:00Z","currency":{"code":"PEN"},"amount":"0.29","detail":{"category":"Caf\u00e9","categoryId":"507f1f77bcf86cd799439000","source":{"code":"CASH","shortDescription":"CASH"}}}],"nextCursor":"opaque+cursor"}';
      final result = await repository.searchMovements(
        from: DateTime.utc(2026, 6, 30, 13, 44),
        to: DateTime.utc(2026, 6, 30, 23, 59),
        includeUndated: true,
        encodedCursor: 'previous+cursor',
      );

      expect(adapter.request.uri.path, '/poc/personal-finances/v1/movements');
      expect(adapter.request.uri.queryParameters['direction'], 'ALL');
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
      expect(result.items.single.money.amount, 29);
      expect(result.items.single.source, 'CASH');
      expect(result.items.single.sourceShortDescription, 'CASH');
      final expense = result.items.single as Expense;
      expect(expense.categoryId, '507f1f77bcf86cd799439000');
      expect(expense.category, 'Caf\u00e9');
      expect(result.nextCursor, 'opaque+cursor');
    },
  );

  test(
    'given a mixed page when decoded then valid expenses and the cursor are retained',
    () async {
      adapter.body = '''
        {
          "movements": [
            {
              "id": "expense-a",
              "direction": "EXPENSE",
              "date": "2026-11-25T20:58:23Z",
              "detail": {"recipient": "Comercio de prueba", "source": {"code": "BCP_EXPENSES_DEBIT_CARD", "shortDescription": "YAPE"}},
              "currency": {"code": "PEN", "symbol": "S/"},
              "amount": "3.89"
            },
            {"id": "expense-without-details"},
            {
              "id": "expense-unknown-currency",
              "direction": "EXPENSE",
              "date": "2026-11-25T20:58:23Z",
              "detail": {"source": {"code": "MANUAL", "shortDescription": "MANUAL"}},
              "currency": {"code": "UNKNOWN"},
              "amount": "12.00"
            }
          ],
          "nextCursor": "next-page"
        }
      ''';

      final page = await repository.searchMovements(
        from: DateTime.utc(2026, 11, 1),
        to: DateTime.utc(2026, 11, 30),
        includeUndated: false,
      );

      expect(page.items.map((expense) => expense.id), [
        'expense-a',
        'expense-unknown-currency',
      ]);
      expect(page.items.first.money.amount, 389);
      expect(page.items[1].money.currency.code, 'UNKNOWN');
      expect(page.omittedCount, 1);
      expect(page.nextCursor, 'next-page');
    },
  );
  test(
    'given missing expense fields when decoded then the repository fails',
    () async {
      adapter.body = '{"movements":[{"id":"one","direction":"EXPENSE"}]}';
      await expectLater(
        repository.searchMovements(
          from: DateTime.utc(2026),
          to: DateTime.utc(2027),
          includeUndated: false,
        ),
        throwsA(isA<DecodingFailure>()),
      );
    },
  );

  test(
    'calendar uses authoritative totals and preserves the daily breakdown',
    () async {
      adapter.body =
          '{"expenses":{"totalAmount":"80.97","days":[{"date":"2026-12-12","totalAmount":"12.00","currency":"PEN"}]},"incomes":{"totalAmount":"51.00","days":[]},"netDays":[{"date":"2026-12-12","totalAmount":"-12.00","currency":"PEN"}]}';
      final result = await repository.summarize(
        from: DateTime.utc(2026, 12, 1),
        to: DateTime.utc(2026, 12, 31, 23, 59, 59),
        targetCurrency: 'PEN',
      );

      expect(adapter.request.uri.path, endsWith('/movements/summary'));
      expect(adapter.request.receiveTimeout, const Duration(seconds: 20));
      expect(adapter.request.uri.queryParameters['targetCurrency'], 'PEN');
      expect(result.expenses.totalAmount, '80.97');
      expect(
        result.expenses.byDay[DateTime(2026, 12, 12)]?.totalAmount,
        '12.00',
      );
      expect(result.incomes.totalAmount, '51.00');
    },
  );

  test(
    'expense analysis preserves server amounts, ratios and percentages',
    () async {
      adapter.body =
          '{"currencies":[{"currency":"PEN","totalAmount":"80.97","categories":[{"name":"Mercado","amount":"12.00","ratio":0.321,"percentage":32}]}]}';
      final result = await ExpenseAnalysisRepository(transport).read(
        from: DateTime.utc(2026, 12, 1),
        to: DateTime.utc(2026, 12, 31, 23, 59, 59),
      );

      expect(adapter.request.uri.path, endsWith('/expenses/analysis'));
      expect(result.single.totalAmount, '80.97');
      expect(result.single.categories.single.ratio, 0.321);
      expect(result.single.categories.single.percentage, 32);
    },
  );

  test(
    'given a no-content sync when decoded then it returns an empty result',
    () async {
      adapter.status = 204;
      expect(
        await MovementRepository(transport).sync('test-gmail-token'),
        isEmpty,
      );
      expect(adapter.request.uri.path, endsWith('/movements/sync'));
      expect(adapter.request.receiveTimeout, Duration.zero);
      expect(adapter.request.connectTimeout, const Duration(seconds: 5));
      expect(adapter.request.sendTimeout, const Duration(seconds: 20));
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
