import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;

/// Converts UTC instants and civil times without using the device's zone.
class ExpenseTimeZone {
  ExpenseTimeZone(String id) : _location = _zones[id] ?? tz.getLocation(id);

  static final Map<String, tz.Location> _zones = _initialize();
  final tz.Location _location;

  static Map<String, tz.Location> _initialize() {
    data.initializeTimeZones();
    return tz.timeZoneDatabase.locations;
  }

  static bool supports(String id) => id == 'UTC' || _zones.containsKey(id);

  static Iterable<String> get identifiers => [
    'UTC',
    ..._zones.keys.where((id) => id != 'UTC' && id.contains('/')),
  ];

  DateTime wallTime(DateTime instant) {
    final local = tz.TZDateTime.from(instant, _location);
    return DateTime.utc(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
      local.second,
      local.millisecond,
      local.microsecond,
    );
  }

  DateTime instantFromWallTime(DateTime wall) => tz.TZDateTime(
    _location,
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
    wall.second,
    wall.millisecond,
    wall.microsecond,
  ).toUtc();

  /// Inclusive calendar-day end with the same millisecond precision as MongoDB.
  DateTime endOfDay(DateTime day) => instantFromWallTime(
    DateTime.utc(day.year, day.month, day.day + 1),
  ).subtract(const Duration(milliseconds: 1));
}
