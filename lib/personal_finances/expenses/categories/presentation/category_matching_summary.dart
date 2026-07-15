import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

typedef CategoryMatchingClause = ({IconData icon, String text});

List<CategoryMatchingClause> categoryMatchingClauses(
  BuildContext context, {
  required CurrencyCode currency,
  required List<RecipientPattern> recipientPatterns,
  required CategoryMatching matching,
}) {
  String money(int value) =>
      '${currency.symbol} ${formatMinorUnits(value, precision: currency.decimalPrecision)}';
  String clock(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  final clauses = <CategoryMatchingClause>[];
  void add(IconData icon, String text) => clauses.add((icon: icon, text: text));
  final inclusions = recipientPatterns.where(
    (pattern) => pattern.code == RecipientPatternCode.contains,
  );
  final exclusions = recipientPatterns.where(
    (pattern) => pattern.code == RecipientPatternCode.notContains,
  );
  if (inclusions.isNotEmpty) {
    final terms = [for (final pattern in inclusions) '«${pattern.value}»'];
    add(
      Icons.person_search_outlined,
      context.tr('El destinatario contiene {terms}', {
        'terms': _join(context, terms, conjunction: 'o'),
      }),
    );
  }
  if (exclusions.isNotEmpty) {
    add(
      Icons.person_off_outlined,
      context.tr(
        'El destinatario está indicado y no contiene ninguno de estos términos ({terms})',
        {'terms': exclusions.map((term) => '«${term.value}»').join(', ')},
      ),
    );
  }
  if (matching.amount case final amount?) {
    add(
      Icons.payments_outlined,
      context.tr(
        switch (amount.operator) {
          AmountMatchOperator.greaterThan => 'El monto es mayor que {value}',
          AmountMatchOperator.lessThan => 'El monto es menor que {value}',
          AmountMatchOperator.equal => 'El monto es igual a {value}',
          AmountMatchOperator.between =>
            'El monto está entre {value} y {upper}',
        },
        {
          'value': money(amount.value),
          if (amount.upperValue case final upper?) 'upper': money(upper),
        },
      ),
    );
  }
  if (matching.time case final time?) {
    final crossesMidnight =
        time.upperValue != null && time.value > time.upperValue!;
    add(
      Icons.schedule_outlined,
      context.tr(
        switch (time.operator) {
          TimeMatchOperator.after => 'Ocurre después de las {value}',
          TimeMatchOperator.before => 'Ocurre antes de las {value}',
          TimeMatchOperator.between when crossesMidnight =>
            'Ocurre entre las {value} y las {upper} del día siguiente',
          TimeMatchOperator.between => 'Ocurre entre las {value} y las {upper}',
        },
        {
          'value': clock(time.value),
          if (time.upperValue case final upper?) 'upper': clock(upper),
        },
      ),
    );
  }
  if (matching.days.isNotEmpty) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayName = DateFormat.EEEE(locale);
    final days = matching.days.toList()..sort();
    final names = [
      for (final day in days) dayName.format(DateTime.utc(2024, 1, day)),
    ];
    add(
      Icons.calendar_today_outlined,
      context.tr('El día es {days}', {
        'days': _join(context, names, conjunction: 'o'),
      }),
    );
  }
  return clauses;
}

class CategoryMatchingSummary extends StatelessWidget {
  const CategoryMatchingSummary({required this.clauses, super.key});

  final List<CategoryMatchingClause> clauses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const foreground = DesignSummaryCard.foreground;
    return DesignSummaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(
              'La categoría se aplica automáticamente al gasto cuando:',
            ),
            style: theme.textTheme.labelLarge?.copyWith(color: foreground),
          ),
          for (final clause in clauses)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(clause.icon, size: 18, color: foreground),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      clause.text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _join(
  BuildContext context,
  List<String> parts, {
  required String conjunction,
}) {
  if (parts.length == 1) return parts.single;
  return '${parts.take(parts.length - 1).join(', ')} ${context.tr(conjunction)} ${parts.last}';
}
