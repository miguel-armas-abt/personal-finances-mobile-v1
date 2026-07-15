import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/movement_tile.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_PE');
  });

  test('given a comment when choosing a title then it takes priority', () {
    expect(expenseTitle(_expense(comment: '  Pago  ')), 'Pago');
    expect(expenseTitle(_expense(comment: '   ')), 'PLIN');
  });
  test(
    'given a recipient on a manual movement then the title uses its source',
    () {
      expect(expenseTitle(_expense(isGmail: false)), 'Gasto');
    },
  );

  testWidgets('given a long comment then the expense row truncates it', (
    tester,
  ) async {
    const comment =
        'Comentario muy largo que no cabe en una sola línea del gasto';
    var opened = false;
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 230,
            child: MovementTile(
              expense: _expense(comment: comment),
              onOpen: () => opened = true,
            ),
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(find.text(comment));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(find.bySemanticsLabel(RegExp(RegExp.escape(comment))), findsWidgets);
    await tester.tap(find.text(comment));
    expect(opened, isTrue);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('given an expense when its row is pressed then detail opens', (
    tester,
  ) async {
    var detailOpened = false;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light(),
        home: Scaffold(
          body: MovementTile(
            expense: _expense(),
            onOpen: () => detailOpened = true,
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(find.text('PLIN'));
    expect(title.style?.color, AppTheme.ink);
    expect(find.text('S/280,00'), findsOneWidget);
    expect(find.text('TRANSFERENCIAS'), findsOneWidget);
    final sign = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color ==
              AppTheme.calendarExpenseSummaryAccent &&
          (widget.decoration as BoxDecoration).shape == BoxShape.circle,
    );
    expect(sign, findsOneWidget);
    expect(
      tester.getTopRight(find.text('S/280,00')).dx,
      lessThan(tester.getTopLeft(sign).dx),
    );
    expect(
      tester.getTopRight(sign).dx,
      tester.getTopRight(find.byType(MovementTile)).dx - 13,
    );
    expect(
      tester.widget<Text>(find.text('S/280,00')).style?.color,
      AppTheme.ink,
    );

    await tester.tap(find.text('PLIN'));
    await tester.pump();

    expect(detailOpened, isTrue);
  });
}

Expense _expense({String? comment, bool isGmail = true}) {
  return Expense(
    id: 'expense-id',
    gmailMessageId: isGmail ? 'gmail-id' : null,
    date: DateTime(2026, 6, 30, 13, 44),
    money: const Money(amount: 28000, currency: CurrencyCode.pen),
    source: 'BCP_EXPENSES_DEBIT_CARD',
    recipient: 'PLIN',
    category: 'Transferencias',
    comments: comment,
  );
}
