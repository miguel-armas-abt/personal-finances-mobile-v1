import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/mapper/expense_response_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/mapper/income_mapper.dart';

Movement mapMovement(MovementResponseDto row) => switch (row.direction) {
  TransactionDirection.INCOME => mapIncome(row),
  TransactionDirection.EXPENSE => mapExpense(row),
  null => throw const FormatException('Missing movement direction'),
};

MovementPage<T> mapMovementPage<T extends Movement>(
  MovementSearchResponseDto response, {
  required T Function(MovementResponseDto) map,
  required void Function(int, FormatException) onInvalidMovement,
}) {
  final rows = requireValue(response.movements, 'movements');
  final items = <T>[];
  for (final (index, row) in rows.indexed) {
    try {
      items.add(map(row));
    } on FormatException catch (error) {
      onInvalidMovement(index, error);
    }
  }
  final omittedCount = rows.length - items.length;
  if (omittedCount > 0 && items.isEmpty) {
    throw const FormatException('No valid movements in page');
  }
  return MovementPage(
    items: List.unmodifiable(items),
    nextCursor: response.nextCursor,
    omittedCount: omittedCount,
  );
}
