class DailyMovementTotal {
  const DailyMovementTotal({
    required this.date,
    required this.totalAmount,
    required this.currency,
  });

  final DateTime date;
  final String totalAmount;
  final String currency;
}
