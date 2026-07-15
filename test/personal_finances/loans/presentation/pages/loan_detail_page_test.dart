import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/model/loan.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/controllers/loans_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/pages/loan_detail_page.dart';

void main() {
  for (final amountAndDateEditable in [false, true]) {
    testWidgets(
      'given a loan payment, tapping opens its movement edit form (manual: $amountAndDateEditable)',
      (tester) async {
        await _pumpDetail(tester, amountAndDateEditable: amountAndDateEditable);
        final payment = find.byKey(const ValueKey('payment'));
        await tester.ensureVisible(payment);
        await tester.tap(payment);
        await tester.pumpAndSettle();

        expect(find.text('Edit income'), findsOneWidget);
        final amount = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Amount'),
        );
        final comment = tester.widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Note'),
        );
        expect(amount.enabled, amountAndDateEditable);
        expect(amount.controller?.text, '10.00');
        expect(comment.enabled, true);
        expect(comment.controller?.text, 'Payment note');
        expect(
          find.text('Imported from Gmail'),
          amountAndDateEditable ? findsNothing : findsOneWidget,
        );
      },
    );
  }

  testWidgets('delete confirmation preserves transactions by default', (
    tester,
  ) async {
    await _pumpDetail(tester);
    await tester.tap(find.byTooltip('Delete loan'));
    await tester.pumpAndSettle();

    final option = find.byType(CheckboxListTile);
    expect(tester.widget<CheckboxListTile>(option).value, isFalse);
    expect(
      find.text(
        'The original transaction and all payments will stay in the calendar.',
      ),
      findsOneWidget,
    );
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(
      find.text('The original transaction and all payments will be deleted.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Loan details'), findsOneWidget);
  });
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  bool amountAndDateEditable = true,
}) async {
  final loan = Loan(
    id: 'loan',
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
    payments: [
      LoanPayment(
        id: 'payment',
        amount: 1000,
        date: DateTime.utc(2027, 1, 2),
        amountAndDateEditable: amountAndDateEditable,
        comments: 'Payment note',
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currenciesProvider.overrideWith((_) => [CurrencyCode.pen]),
        loansProvider.overrideWith((_) async => [loan]),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: LoanDetailPage(loan: loan),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
