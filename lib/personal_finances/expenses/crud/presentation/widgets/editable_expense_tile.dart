import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/expense_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/expense_card_transition.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/widgets/expense_tile.dart';

class EditableExpenseTile extends StatelessWidget {
  const EditableExpenseTile({required this.expense, this.index = 0, super.key});

  final Expense expense;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpenseCardTransition(
      closedColor: theme.cardTheme.color ?? theme.colorScheme.surface,
      closedBuilder: (context, open) =>
          ExpenseTile(expense: expense, index: index, onOpen: open),
      pageBuilder: (context) => ExpenseFormPage(expense: expense),
    );
  }
}
