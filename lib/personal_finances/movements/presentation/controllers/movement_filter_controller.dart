import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';

final movementFilterProvider = AsyncNotifierProvider.autoDispose
    .family<MovementFilterController, MovementFilterResults, MovementFilter>(
      MovementFilterController.new,
    );

class MovementFilterResults {
  const MovementFilterResults(
    this.items,
    this.nextCursor, {
    this.loadingMore = false,
    this.pageFailed = false,
  });

  final List<Movement> items;
  final String? nextCursor;
  final bool loadingMore;
  final bool pageFailed;
}

class MovementFilterController extends AsyncNotifier<MovementFilterResults> {
  MovementFilterController(this._filter);

  final MovementFilter _filter;
  final _usedCursors = <String>{};
  int _generation = 0;

  @override
  Future<MovementFilterResults> build() async {
    _generation++;
    _usedCursors.clear();
    ref.watch(movementRevisionProvider);
    final repository = ref.watch(movementFilterReaderProvider);
    final first = await repository.filterMovements(_filter);
    return MovementFilterResults(first.items, first.nextCursor);
  }

  Future<void> loadMore() async {
    final previous = state.asData?.value;
    final cursor = previous?.nextCursor;
    if (previous == null || cursor == null || previous.loadingMore) return;

    final generation = _generation;
    state = AsyncData(
      MovementFilterResults(previous.items, cursor, loadingMore: true),
    );
    try {
      final page = await ref
          .read(movementFilterReaderProvider)
          .filterMovements(_filter, encodedCursor: cursor);
      if (!ref.mounted || _generation != generation) return;
      _usedCursors.add(cursor);
      final merged = {
        for (final item in previous.items) (item.direction, item.id): item,
        for (final item in page.items) (item.direction, item.id): item,
      };
      state = AsyncData(
        MovementFilterResults(
          List.unmodifiable(merged.values),
          _usedCursors.contains(page.nextCursor) ? null : page.nextCursor,
        ),
      );
    } catch (_) {
      if (!ref.mounted || _generation != generation) return;
      state = AsyncData(
        MovementFilterResults(previous.items, cursor, pageFailed: true),
      );
    }
  }
}
