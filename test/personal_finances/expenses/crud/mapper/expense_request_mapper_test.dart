import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/mapper/expense_request_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  test('cash expense creation sends its code with optional fields omitted', () {
    final request = ExpenseWriteRequest(
      date: DateTime.utc(2026, 12, 7, 16),
      currency: CurrencyCode.pen,
      amount: 1234,
      source: 'CASH',
      comments: '',
    );

    final dto = toSaveExpenseDto(request);
    expect(dto.toJson(), isNot(contains('userEmail')));
    final detail = dto.detail;
    expect(detail.toJson()['source'], 'CASH');
    expect(detail.toJson(), isNot(contains('recipient')));
    expect(detail.categoryId, isNull);
    expect(detail.comments, isNull);
  });

  test(
    'given expense write request when mapped then date uses backend format',
    () {
      final request = ExpenseWriteRequest(
        date: DateTime.utc(2026, 6, 30, 13, 44, 0, 999),
        currency: CurrencyCode.pen,
        amount: 28100,
        source: 'BCP_EXPENSES_DEBIT_CARD',
        categoryId: '507f1f77bcf86cd799439000',
        comments: 'Menú, café y piña',
      );

      final json = toUpdateExpenseDto(request).toJson();

      expect(json['date'], '2026-06-30T13:44:00Z');
      expect(json['amount'], '281.00');
      expect(json['detail']['categoryId'], request.categoryId);
      expect(json['detail'], isNot(contains('category')));
      expect(json['detail'], isNot(contains('recipient')));
      expect(json['detail']['comments'], 'Menú, café y piña');
    },
  );
}
