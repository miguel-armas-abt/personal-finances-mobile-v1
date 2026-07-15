import 'package:finances_api/finances_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/mapper/category_request_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

void main() {
  test('only an explicit removal serializes an empty icon', () {
    const category = ExpenseCategory(
      name: 'Ocio',
      icon: '',
      currency: CurrencyCode.pen,
      limit: CategoryLimit(amount: 100, isExceeded: false, balance: 100),
      recipientPatterns: [],
    );

    final serialized = toUpdateCategoryDto(
      category,
      updateExistingExpenses: false,
    ).toJson();
    expect(serialized['icon'], '');
  });

  test(
    'category matching round trips exact amounts, times, weekdays and exclusions',
    () {
      const matching = CategoryMatching(
        amount: CategoryAmountCondition(
          operator: AmountMatchOperator.between,
          value: 600,
          upperValue: 1000,
        ),
        time: CategoryTimeCondition(
          operator: TimeMatchOperator.between,
          value: 480,
          upperValue: 555,
        ),
        days: {DateTime.monday, DateTime.wednesday},
      );
      const categories = [
        ExpenseCategory(
          currency: CurrencyCode('JPY', '¥', decimalPrecision: 0),
          name: 'Transporte',
          icon: 'transport',
          id: '507f1f77bcf86cd799439000',
          limit: CategoryLimit(
            amount: 10000,
            isExceeded: false,
            balance: 10000,
          ),
          recipientPatterns: [
            RecipientPattern(
              code: RecipientPatternCode.contains,
              value: 'Taxi',
            ),
            RecipientPattern(
              code: RecipientPatternCode.notContains,
              value: 'José',
            ),
          ],
          matching: matching,
        ),
      ];
      final request = toCreateCategoryDto(categories.single);
      expect(request.currency, 'JPY');
      expect(request.name, 'Transporte');
      expect(request.toJson()['icon'], 'transport');
      expect(
        toUpdateCategoryDto(
          categories.single,
          updateExistingExpenses: false,
        ).toJson()['icon'],
        'transport',
      );
      expect(request.limit, '10000');
      expect(request.matching?.amount?.value, '600');
      expect(request.matching?.time?.upperValue, '09:15');
      expect(request.matching?.days, {'MONDAY', 'WEDNESDAY'});
      expect(request.recipientPatterns?.map((pattern) => pattern.code), [
        'CONTAINS',
        'NOT_CONTAINS',
      ]);

      final result = mapCategories([
        ExpenseCategoryResponse(
          name: 'Transporte',
          icon: 'transport',
          id: categories.single.id,
          currency: ExpenseCategoryCurrency(
            code: 'JPY',
            symbol: '¥',
            decimalPrecision: 0,
          ),
          limit: ExpenseCategoryLimit(
            amount: '100.00',
            isExceeded: false,
            balance: '100.00',
          ),
          recipientPatterns: [
            ExpenseCategoryRecipientPatternResponse(
              code: 'CONTAINS',
              value: 'Taxi',
            ),
            ExpenseCategoryRecipientPatternResponse(
              code: 'NOT_CONTAINS',
              value: 'José',
            ),
          ],
          matching: request.matching,
        ),
        ExpenseCategoryResponse(
          name: 'Servicios',
          currency: ExpenseCategoryCurrency(code: 'PEN', symbol: 'S/'),
          id: '507f1f77bcf86cd799439001',
          limit: ExpenseCategoryLimit(
            amount: '100.00',
            isExceeded: false,
            balance: '100.00',
          ),
        ),
      ]);
      expect(
        result.first.recipientPatterns.last.code,
        RecipientPatternCode.notContains,
      );
      expect(result.first.matching?.time?.value, 480);
      expect(result.first.matching?.amount?.upperValue, 1000);
      expect(result.first.matching?.days, matching.days);
      expect(result.first.id, categories.single.id);
      expect(result.first.icon, 'transport');
      expect(result.last.icon, isNull);
      expect(
        toCreateCategoryDto(result.last).toJson().containsKey('icon'),
        isFalse,
      );
      expect(
        toUpdateCategoryDto(
          result.last,
          updateExistingExpenses: false,
        ).toJson().containsKey('icon'),
        isFalse,
      );
      expect(result.first.currency.code, 'JPY');
      expect(result.first.currency.decimalPrecision, 0);
      expect(result.last.currency, CurrencyCode.pen);
      expect(result.last.matching, isNull);
    },
  );
}
