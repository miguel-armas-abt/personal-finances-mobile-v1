import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_view_selector.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';

class CategoryBudgetPeriodPicker extends StatelessWidget {
  const CategoryBudgetPeriodPicker({
    required this.period,
    required this.onSelected,
    super.key,
  });

  final CategoryBudgetPeriod period;
  final ValueChanged<CategoryBudgetPeriod>? onSelected;

  @override
  Widget build(BuildContext context) =>
      DesignViewSelector<CategoryBudgetPeriod>(
        options: {
          CategoryBudgetPeriod.monthly: context.tr('Mensual'),
          CategoryBudgetPeriod.annual: context.tr('Anual'),
        },
        selected: period,
        onSelected: onSelected,
      );
}
