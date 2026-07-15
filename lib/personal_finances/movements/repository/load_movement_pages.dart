import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';

Future<List<T>> loadMovementPages<T extends Movement>(
  Future<MovementPage<T>> Function(String?) loadPage, {
  required bool Function() isActive,
}) async {
  final byId = <String, T>{};
  final seenCursors = <String>{};
  String? cursor;
  while (isActive()) {
    final page = await loadPage(cursor);
    if (!isActive()) break;
    for (final item in page.items) {
      byId[item.id] = item;
    }
    final nextCursor = page.nextCursor;
    if (nextCursor == null ||
        nextCursor.isEmpty ||
        !seenCursors.add(nextCursor)) {
      break;
    }
    cursor = nextCursor;
  }
  return List.unmodifiable(byId.values);
}
