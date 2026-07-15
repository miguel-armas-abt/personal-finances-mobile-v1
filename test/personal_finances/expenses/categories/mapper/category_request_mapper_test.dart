import 'dart:convert';

import 'package:finances_api/finances_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/mapper/category_request_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

void main() {
  test(
    'annual cadence and date-only window round trip without changing expense identity',
    () {
      ExpenseCategoryResponse record({
        String? start = '2027-01-01',
        String? end = '2028-01-01',
      }) => ExpenseCategoryResponse.fromJson({
        'id': '507f1f77bcf86cd799439000',
        'name': 'Viajes',
        'icon': {'color': 'BLUE'},
        'currency': {'code': 'CLF', 'symbol': 'CLF', 'decimalPrecision': 4},
        'limit': {
          'amount': '100.0123',
          'isExceeded': false,
          'balance': '50.0102',
          'usageRatio': 0.5,
        },
        'budgetStart': ?start,
        'budgetEndExclusive': ?end,
        'budgetPeriod': 'ANNUAL',
      });
      final category = mapCategory(record());
      expect(category.budgetPeriod, CategoryBudgetPeriod.annual);
      expect(category.icon.color, CategoryIconColor.blue);
      expect(category.budgetWindow?.start, DateTime.utc(2027));
      expect(category.budgetWindow?.endExclusive, DateTime.utc(2028));
      expect(category.limit.balance, 500102);
      expect(
        toCreateCategoryDto(_draft(category)).toJson()['budgetPeriod'],
        'ANNUAL',
      );
      final update = toUpdateCategoryDto(
        _draft(category),
        updateExistingExpenses: true,
      ).toJson();
      expect(update['budgetPeriod'], 'ANNUAL');
      expect(update['limit'], '100.0123');
      expect(
        () => mapCategory(record(start: '2028-02-01')),
        throwsFormatException,
      );
      expect(() => mapCategory(record(end: null)), throwsFormatException);
    },
  );

  test('groups the icon and resets both fields with an empty object', () {
    const selected = CategoryDraft(
      name: 'Ocio',
      currency: CurrencyCode.pen,
      budgetPeriod: CategoryBudgetPeriod.monthly,
      limit: 100,
      recipientPatterns: [],
      icon: CategoryIcon(name: 'food', color: CategoryIconColor.teal),
    );
    const automatic = CategoryDraft(
      name: 'Ocio',
      currency: CurrencyCode.pen,
      budgetPeriod: CategoryBudgetPeriod.monthly,
      limit: 100,
      recipientPatterns: [],
    );

    final create = jsonDecode(jsonEncode(toCreateCategoryDto(selected))) as Map;
    expect(create['icon'], {'name': 'food', 'color': 'TEAL'});
    expect(toCreateCategoryDto(automatic).toJson(), isNot(contains('icon')));
    final update =
        jsonDecode(
              jsonEncode(
                toUpdateCategoryDto(automatic, updateExistingExpenses: true),
              ),
            )
            as Map;
    expect(update['icon'], isEmpty);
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
      const category = CategoryDraft(
        currency: CurrencyCode('JPY', '¥', decimalPrecision: 0),
        name: 'Transporte',
        icon: CategoryIcon(name: 'transport'),
        budgetPeriod: CategoryBudgetPeriod.monthly,
        limit: 10000,
        recipientPatterns: [
          RecipientPattern(code: RecipientPatternCode.contains, value: 'Taxi'),
          RecipientPattern(
            code: RecipientPatternCode.notContains,
            value: 'José',
          ),
        ],
        matching: matching,
      );
      const id = '507f1f77bcf86cd799439000';
      final request = toCreateCategoryDto(category);
      expect(request.currency, 'JPY');
      expect(request.name, 'Transporte');
      expect(request.icon?.name, 'transport');
      expect(
        toUpdateCategoryDto(category, updateExistingExpenses: false).icon?.name,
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

      final result = mapCategoryBudget(
        ExpenseBudgetSummary(
          categories: [
            ExpenseCategoryResponse(
              name: 'Transporte',
              icon: ExpenseCategoryIcon(name: 'transport'),
              id: id,
              currency: ExpenseCategoryCurrency(
                code: 'JPY',
                symbol: '¥',
                decimalPrecision: 0,
              ),
              budgetPeriod: ExpenseCategoryBudgetPeriod.MONTHLY,
              limit: ExpenseCategoryLimit(
                amount: '100.00',
                isExceeded: false,
                balance: '100.00',
                usageRatio: 0,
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
              budgetPeriod: ExpenseCategoryBudgetPeriod.MONTHLY,
              limit: ExpenseCategoryLimit(
                amount: '100.00',
                isExceeded: false,
                balance: '100.00',
                usageRatio: 0,
              ),
            ),
          ],
          totals: [],
        ),
      ).categories;
      expect(
        result.first.recipientPatterns.last.code,
        RecipientPatternCode.notContains,
      );
      expect(result.first.matching?.time?.value, 480);
      expect(result.first.matching?.amount?.upperValue, 1000);
      expect(result.first.matching?.days, matching.days);
      expect(result.first.id, id);
      expect(result.first.icon.name, 'transport');
      expect(result.last.icon, const CategoryIcon());
      expect(
        toCreateCategoryDto(_draft(result.last)).toJson().containsKey('icon'),
        isFalse,
      );
      expect(
        toUpdateCategoryDto(
          _draft(result.last),
          updateExistingExpenses: false,
        ).icon?.toJson(),
        isEmpty,
      );
      expect(result.first.currency.code, 'JPY');
      expect(result.first.currency.decimalPrecision, 0);
      expect(result.last.currency, CurrencyCode.pen);
      expect(result.last.matching, isNull);
      expect(result.last.budgetPeriod, CategoryBudgetPeriod.monthly);
      expect(result.last.budgetWindow, isNull);
    },
  );
}

CategoryDraft _draft(ExpenseCategory category) => CategoryDraft(
  name: category.name,
  currency: category.currency,
  budgetPeriod: category.budgetPeriod,
  limit: category.limit.amount,
  recipientPatterns: category.recipientPatterns,
  matching: category.matching,
  icon: category.icon,
);
