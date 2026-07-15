/// Returns the Lima wall-clock fields for an instant.
///
/// Expense API dates are UTC instants. Lima currently uses UTC-05:00; this
/// conversion keeps date presentation independent of the device timezone.
/// The returned value is represented as UTC so its wall-clock fields are not
/// shifted again by the device when formatted.
DateTime limaWallTime(DateTime instant) =>
    instant.toUtc().subtract(const Duration(hours: 5));

/// Converts Lima wall-clock fields to their corresponding UTC instant.
DateTime limaInstantFromWallTime(DateTime wallTime) => DateTime.utc(
  wallTime.year,
  wallTime.month,
  wallTime.day,
  wallTime.hour,
  wallTime.minute,
  wallTime.second,
  wallTime.millisecond,
  wallTime.microsecond,
).add(const Duration(hours: 5));
