import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';

void main() {
  test('the same instant can belong to different calendar months', () {
    final instant = DateTime.utc(2027, 1, 1, 3);
    expect(
      ExpenseTimeZone('America/Lima').wallTime(instant),
      DateTime.utc(2026, 12, 31, 22),
    );
    expect(
      ExpenseTimeZone('Asia/Tokyo').wallTime(instant),
      DateTime.utc(2027, 1, 1, 12),
    );
  });

  test(
    'local calendar days include DST transitions at millisecond precision',
    () {
      final zone = ExpenseTimeZone('America/New_York');
      final spring = DateTime.utc(2026, 3, 8);
      final autumn = DateTime.utc(2026, 11, 1);
      expect(
        zone.endOfDay(spring).difference(zone.instantFromWallTime(spring)),
        const Duration(hours: 23) - const Duration(milliseconds: 1),
      );
      expect(
        zone.endOfDay(autumn).difference(zone.instantFromWallTime(autumn)),
        const Duration(hours: 25) - const Duration(milliseconds: 1),
      );
    },
  );

  test('a nonexistent wall time fails a UTC round trip', () {
    final zone = ExpenseTimeZone('Europe/Madrid');
    final missingTime = DateTime.utc(2026, 3, 29, 2, 30);
    expect(
      zone.wallTime(zone.instantFromWallTime(missingTime)),
      isNot(missingTime),
    );
  });
}
