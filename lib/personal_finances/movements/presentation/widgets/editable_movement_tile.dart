import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/movement_card_transition.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/widgets/movement_tile.dart';

class EditableMovementTile extends StatelessWidget {
  const EditableMovementTile({required this.expense, super.key});

  final Movement expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MovementCardTransition(
      closedColor: theme.cardTheme.color ?? theme.colorScheme.surface,
      closedBuilder: (context, open) =>
          MovementTile(expense: expense, onOpen: open),
      pageBuilder: (context) => MovementFormPage(expense: expense),
    );
  }
}
