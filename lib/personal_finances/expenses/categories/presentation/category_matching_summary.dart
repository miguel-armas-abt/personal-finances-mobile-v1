import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';

String categoryMatchingSummary(
  BuildContext context, {
  required CurrencyCode currency,
  required List<RecipientPattern> recipientPatterns,
  required CategoryMatching matching,
}) {
  String money(int value) =>
      '${currency.symbol} ${formatMinorUnits(value, precision: currency.decimalPrecision)}';
  String clock(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  final currencyCode = currency.code;
  final clauses = <String>[];
  final inclusions = recipientPatterns.where(
    (pattern) => pattern.code == RecipientPatternCode.contains,
  );
  final exclusions = recipientPatterns.where(
    (pattern) => pattern.code == RecipientPatternCode.notContains,
  );
  if (inclusions.isNotEmpty) {
    final terms = [
      for (final pattern in inclusions)
        context.tr('contiene «{text}»', {'text': pattern.value}),
    ];
    clauses.add(
      context.tr(
        terms.length == 1
            ? 'el destinatario {terms}'
            : 'el destinatario cumple alguna de estas alternativas ({terms})',
        {'terms': _join(context, terms, conjunction: 'o')},
      ),
    );
  }
  if (exclusions.isNotEmpty) {
    clauses.add(
      context.tr(
        'hay un destinatario y su texto no contiene ninguno de estos términos ({terms})',
        {'terms': exclusions.map((term) => '«${term.value}»').join(', ')},
      ),
    );
  }
  if (matching.amount case final amount?) {
    clauses.add(
      context.tr(
        switch (amount.operator) {
          AmountMatchOperator.greaterThan =>
            'el monto en {currency} es mayor que {value}',
          AmountMatchOperator.lessThan =>
            'el monto en {currency} es menor que {value}',
          AmountMatchOperator.equal =>
            'el monto en {currency} es igual a {value}',
          AmountMatchOperator.between =>
            'el monto en {currency} está entre {value} y {upper}',
        },
        {
          'currency': currencyCode,
          'value': money(amount.value),
          if (amount.upperValue case final upper?) 'upper': money(upper),
        },
      ),
    );
  }
  if (matching.time case final time?) {
    final crossesMidnight =
        time.upperValue != null && time.value > time.upperValue!;
    clauses.add(
      context.tr(
        switch (time.operator) {
          TimeMatchOperator.after =>
            'el gasto ocurre después de las {value} (hora de Lima)',
          TimeMatchOperator.before =>
            'el gasto ocurre antes de las {value} (hora de Lima)',
          TimeMatchOperator.between when crossesMidnight =>
            'el gasto ocurre entre las {value} y las {upper} del día siguiente (hora de Lima)',
          TimeMatchOperator.between =>
            'el gasto ocurre entre las {value} y las {upper} (hora de Lima)',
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
    clauses.add(
      context.tr('el día del gasto en Lima es {days}', {
        'days': _join(context, names, conjunction: 'o'),
      }),
    );
  }
  if (clauses.isEmpty) {
    return '';
  }
  return context.tr(
    'Esta categoría se asignará automáticamente cuando {conditions}.',
    {'conditions': _join(context, clauses, conjunction: 'y')},
  );
}

String _join(
  BuildContext context,
  List<String> parts, {
  required String conjunction,
}) {
  if (parts.length == 1) return parts.single;
  return '${parts.take(parts.length - 1).join(', ')} ${context.tr(conjunction)} ${parts.last}';
}
