import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';

ExpenseCategoryCreate toCreateCategoryDto(CategoryDraft category) =>
    ExpenseCategoryCreate(
      name: category.name.trim(),
      icon: category.icon == const CategoryIcon()
          ? null
          : _toIconDto(category.icon),
      currency: category.currency.code,
      budgetPeriod: switch (category.budgetPeriod) {
        CategoryBudgetPeriod.monthly => ExpenseCategoryBudgetPeriod.MONTHLY,
        CategoryBudgetPeriod.annual => ExpenseCategoryBudgetPeriod.ANNUAL,
      },
      limit: formatMinorUnits(
        category.limit,
        precision: category.currency.decimalPrecision,
      ),
      matching: _toMatchingDto(
        category.matching,
        category.currency.decimalPrecision,
      ),
      recipientPatterns: category.recipientPatterns
          .map(
            (pattern) => ExpenseCategoryRecipientPatternRequest(
              code: pattern.code.code,
              value: pattern.value.trim(),
            ),
          )
          .toList(growable: false),
    );

ExpenseCategoryUpdate toUpdateCategoryDto(
  CategoryDraft category, {
  required bool updateExistingExpenses,
}) {
  final body = toCreateCategoryDto(category);
  return ExpenseCategoryUpdate(
    name: body.name,
    icon: body.icon ?? ExpenseCategoryIcon(),
    currency: body.currency,
    budgetPeriod: body.budgetPeriod,
    limit: body.limit,
    matching: body.matching,
    recipientPatterns: body.recipientPatterns,
    updateExistingExpenses: updateExistingExpenses,
  );
}

CategoryBudgetSnapshot mapCategoryBudget(ExpenseBudgetSummary summary) =>
    CategoryBudgetSnapshot(
      categories: List.unmodifiable(summary.categories.map(mapCategory)),
      totals: List.unmodifiable(
        summary.totals.map((total) {
          final currency = _mapCurrency(total.currency);
          return CategoryBudgetTotal(
            period: _mapPeriod(total.budgetPeriod),
            currency: currency,
            amount: parseMinorUnits(
              total.amount,
              precision: currency.decimalPrecision,
            ),
          );
        }),
      ),
    );

CategoryBudgetPeriod _mapPeriod(ExpenseCategoryBudgetPeriod period) =>
    switch (period) {
      ExpenseCategoryBudgetPeriod.MONTHLY => CategoryBudgetPeriod.monthly,
      ExpenseCategoryBudgetPeriod.ANNUAL => CategoryBudgetPeriod.annual,
    };

ExpenseCategory mapCategory(ExpenseCategoryResponse category) {
  final currency = _mapCurrency(
    requireValue(category.currency, 'category currency'),
  );
  final precision = currency.decimalPrecision;
  final limit = requireValue(category.limit, 'limit');
  final period = _mapPeriod(
    requireValue(category.budgetPeriod, 'budget period'),
  );
  final ratio = requireValue(limit.usageRatio, 'budget usage ratio').toDouble();
  if (!ratio.isFinite || ratio < 0 || ratio > 1) {
    throw const FormatException('Invalid budget usage ratio');
  }
  return ExpenseCategory(
    id: requireValue(category.id, 'category ID'),
    name: requireValue(category.name, 'category name'),
    icon: CategoryIcon(
      name: category.icon?.name,
      color: _mapIconColor(category.icon?.color),
    ),
    currency: currency,
    budgetPeriod: period,
    budgetWindow: _mapBudgetWindow(
      category.budgetStart,
      category.budgetEndExclusive,
    ),
    limit: CategoryLimit(
      amount: parseMinorUnits(
        requireValue(limit.amount, 'limit amount'),
        precision: precision,
      ),
      isExceeded: requireValue(limit.isExceeded, 'limit status'),
      usageRatio: ratio,
      balance: parseMinorUnits(
        requireValue(limit.balance, 'limit balance'),
        precision: precision,
      ),
    ),
    matching: _mapMatching(category.matching, precision),
    recipientPatterns: List.unmodifiable(
      (category.recipientPatterns ?? const []).map(
        (pattern) => RecipientPattern(
          code: RecipientPatternCode.fromCode(
            requireValue(pattern.code, 'pattern code'),
          ),
          value: requireValue(pattern.value, 'pattern value'),
        ),
      ),
    ),
  );
}

ExpenseCategoryIcon _toIconDto(CategoryIcon icon) =>
    ExpenseCategoryIcon(name: icon.name, color: icon.color?.name.toUpperCase());

CategoryIconColor? _mapIconColor(String? code) => CategoryIconColor.values
    .where((color) => color.name.toUpperCase() == code)
    .firstOrNull;

CategoryBudgetWindow? _mapBudgetWindow(DateTime? start, DateTime? end) {
  if (start == null && end == null) return null;
  final beginning = requireValue(start, 'budget start');
  final ending = requireValue(end, 'budget end');
  if (!ending.isAfter(beginning)) {
    throw const FormatException('Invalid calendar budget window');
  }
  return CategoryBudgetWindow(
    DateTime.utc(beginning.year, beginning.month, beginning.day),
    DateTime.utc(ending.year, ending.month, ending.day),
  );
}

CurrencyCode _mapCurrency(ExpenseCategoryCurrency currency) {
  final code = CurrencyCode.fromCode(
    requireValue(currency.code, 'currency code'),
    symbol: currency.symbol,
  );
  final precision = currency.decimalPrecision ?? code.decimalPrecision;
  if (precision < 0 || precision > 4) {
    throw const FormatException('Invalid category currency precision');
  }
  return CurrencyCode(code.code, code.symbol, decimalPrecision: precision);
}

const _days = [
  'MONDAY',
  'TUESDAY',
  'WEDNESDAY',
  'THURSDAY',
  'FRIDAY',
  'SATURDAY',
  'SUNDAY',
];

ExpenseCategoryMatch? _toMatchingDto(
  CategoryMatching? matching,
  int precision,
) {
  if (matching == null) return null;
  final amount = matching.amount;
  final time = matching.time;
  return ExpenseCategoryMatch(
    amount: amount == null
        ? null
        : ExpenseCategoryAmountMatch(
            operator_: amount.operator.code,
            value: formatMinorUnits(amount.value, precision: precision),
            upperValue: amount.upperValue == null
                ? null
                : formatMinorUnits(amount.upperValue!, precision: precision),
          ),
    time: time == null
        ? null
        : ExpenseCategoryTimeMatch(
            operator_: time.operator.code,
            value: _wireTime(time.value),
            upperValue: time.upperValue == null
                ? null
                : _wireTime(time.upperValue!),
          ),
    days: {for (final day in matching.days) _days[day - 1]},
  );
}

CategoryMatching? _mapMatching(ExpenseCategoryMatch? matching, int precision) {
  if (matching == null) return null;
  final amount = matching.amount;
  final time = matching.time;
  return CategoryMatching(
    amount: amount == null
        ? null
        : CategoryAmountCondition(
            operator: AmountMatchOperator.fromCode(amount.operator_),
            value: parseMinorUnits(amount.value, precision: precision),
            upperValue: amount.upperValue == null
                ? null
                : parseMinorUnits(amount.upperValue!, precision: precision),
          ),
    time: time == null
        ? null
        : CategoryTimeCondition(
            operator: TimeMatchOperator.fromCode(time.operator_),
            value: _parseTime(time.value),
            upperValue: time.upperValue == null
                ? null
                : _parseTime(time.upperValue!),
          ),
    days: Set.unmodifiable((matching.days ?? const {}).map(_parseDay)),
  );
}

String _wireTime(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

int _parseTime(String value) {
  if (!RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(value)) {
    throw const FormatException('Invalid category match time');
  }
  return int.parse(value.substring(0, 2)) * 60 + int.parse(value.substring(3));
}

int _parseDay(String value) {
  final index = _days.indexOf(value);
  if (index < 0) throw const FormatException('Invalid category match weekday');
  return index + 1;
}
