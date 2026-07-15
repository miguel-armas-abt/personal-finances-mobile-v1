import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';

import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';

class MovementPage<T extends Movement> {
  const MovementPage({
    required this.items,
    this.nextCursor,
    this.omittedCount = 0,
  });

  final List<T> items;
  final String? nextCursor;
  final int omittedCount;
}

abstract interface class MovementFilterReader {
  Future<MovementPage<Movement>> filterMovements(
    MovementFilter filter, {
    String? encodedCursor,
  });
}

abstract interface class MovementReader {
  Future<MovementPage<Movement>> searchMovements({
    required DateTime from,
    required DateTime to,
    required bool includeUndated,
    String? encodedCursor,
  });

  Future<MovementSummary> summarize({
    required DateTime from,
    required DateTime to,
    required String targetCurrency,
  });
}
